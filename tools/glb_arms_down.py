#!/usr/bin/env python3
"""Brings a rigged model made in a T-pose to rest with its arms down, as the
game's other people rest (21 December: Gary's Smart Mesh Bram, made in a
T-pose, played his clips well once tools/rig_character.py --roll-fit fitted
them, but wherever the game moves his hands itself (Figure3D.reach: the rag
on the bar, a hand on a shoulder, the box held out) it works from the rest
pose, and from arms held straight out it turned his hands palm up and twisted
his arms past what an arm does; tests/body_check.gd found nine such twists
in the Prologue's day, the old Bram, made arms-down, none).

Each upper arm is turned down about the body's forward axis until it hangs
UPPER_OUT out from straight down (Player A's and the old Bram's rest: 13 and
26 degrees), and each forearm then bent forward at the elbow by ELBOW_BEND,
the hands and fingers going with them; and the arm turned about its own
length until the palms face the thighs, the knuckles' line forward, as the
game's others rest (Bram's T-pose had his palms forward: turned down alone
they faced behind him), TWIST_SHOULDER of that turn at the shoulder and the
rest in the forearm, as an arm turns. The mesh is skinned into that
pose with its own weights and written as its new shape, and the rig's rest
and bind are the pose: nothing else in the file changes, the clips included
(tools/rig_person.sh drops them anyway).

    python3 tools/glb_arms_down.py <T-pose model.glb> <out.glb> [--shoulders 9] [--curl 0.6] [--out 40]
--shoulders: first the collarbones turned down by this many degrees (1 January: with the arms
brought down from a T, Tam's and Hob's shoulders stood up by their ears like a footballer's
pads, and Dask's sleeves puffed over his waistcoat). --curl: the fingers, drawn stiff and
spread, let fall into the loose curl of a hand at rest: that much of Figure3D.CURL, half the
spread taken out of them, and the thumb let in a little. --out: how far out from straight down
the arms rest (for clothes: brought right down, Tam's and Hob's shirts folded in on themselves
under the arm, and stood open there when they cheered; half way down is half the fold).
Then tools/rig_person.sh on <out.glb> as on the T-pose file.
"""
import json
import math
import struct
import sys

import numpy as np

UPPER_OUT = 16.0     # degrees out from straight down
ELBOW_BEND = 12.0    # degrees forward at the elbow
TWIST_SHOULDER = 0.6  # of the turn bringing the palms to the thighs, the share the upper arm takes (the forearm the rest)
KNUCKLES_IN = 0.3    # the line across the knuckles, index to little finger: forward, this much in to the body
CURL = {"Index": (16.0, 26.0, 12.0), "Middle": (22.0, 32.0, 14.0), "Ring": (27.0, 36.0, 16.0), "Pinky": (31.0, 40.0, 18.0)}   # (Figure3D.CURL)
TOGETHER = 0.5       # of the fingers' spread, taken out
THUMB_IN = 0.3       # of the way from where the thumb points to where the first finger does
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
DT = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}


def q2m(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def m2q(m):
    t = np.trace(m)
    if t > 0:
        s = math.sqrt(t + 1.0) * 2
        q = [(m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, 0.25 * s]
    elif m[0, 0] > m[1, 1] and m[0, 0] > m[2, 2]:
        s = math.sqrt(1.0 + m[0, 0] - m[1, 1] - m[2, 2]) * 2
        q = [0.25 * s, (m[0, 1] + m[1, 0]) / s, (m[0, 2] + m[2, 0]) / s, (m[2, 1] - m[1, 2]) / s]
    elif m[1, 1] > m[2, 2]:
        s = math.sqrt(1.0 + m[1, 1] - m[0, 0] - m[2, 2]) * 2
        q = [(m[0, 1] + m[1, 0]) / s, 0.25 * s, (m[1, 2] + m[2, 1]) / s, (m[0, 2] - m[2, 0]) / s]
    else:
        s = math.sqrt(1.0 + m[2, 2] - m[0, 0] - m[1, 1]) * 2
        q = [(m[0, 2] + m[2, 0]) / s, (m[1, 2] + m[2, 1]) / s, 0.25 * s, (m[1, 0] - m[0, 1]) / s]
    q = np.array(q)
    return q / np.linalg.norm(q)


def arc(a, b):
    """The rotation matrix turning direction a onto b the shortest way."""
    a = a / np.linalg.norm(a)
    b = b / np.linalg.norm(b)
    v = np.cross(a, b)
    c = float(np.dot(a, b))
    if np.linalg.norm(v) < 1e-9:
        return np.eye(3)
    k = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return np.eye(3) + k + k @ k * (1.0 / (1.0 + c))


def about(p, r):
    """A 4x4 turning by r about the point p."""
    m = np.eye(4)
    m[:3, :3] = r
    m[:3, 3] = p - r @ p
    return m


def main():
    src, out = sys.argv[1], sys.argv[2]
    extra = sys.argv[3:]
    drop = float(extra[extra.index("--shoulders") + 1]) if "--shoulders" in extra else 0.0
    curl = float(extra[extra.index("--curl") + 1]) if "--curl" in extra else 0.0
    upper_out = float(extra[extra.index("--out") + 1]) if "--out" in extra else UPPER_OUT
    b = open(src, "rb").read()
    cl, = struct.unpack("<I", b[12:16])
    j = json.loads(b[20:20 + cl])
    off = 20 + cl
    bl, = struct.unpack("<I", b[off:off + 4])
    binc = bytearray(b[off + 8:off + 8 + bl])
    rest_tail = b[off + 8 + bl:]

    def view(i):
        a = j["accessors"][i]
        v = j["bufferViews"][a["bufferView"]]
        o = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        n = a["count"] * NC[a["type"]]
        assert v.get("byteStride", 0) in (0, NC[a["type"]] * np.dtype(DT[a["componentType"]]).itemsize), "interleaved"
        return o, n, DT[a["componentType"]], NC[a["type"]]

    def get(i):
        o, n, dt, k = view(i)
        return np.frombuffer(bytes(binc[o:o + n * np.dtype(dt).itemsize]), dt).reshape(-1, k).astype(np.float64)

    def put(i, arr):
        o, n, dt, k = view(i)
        data = np.ascontiguousarray(arr.reshape(-1), dtype=dt).tobytes()
        assert len(data) == n * np.dtype(dt).itemsize
        binc[o:o + len(data)] = data

    nodes = j["nodes"]
    par = {}
    for i, n in enumerate(nodes):
        for c in n.get("children", []):
            par[c] = i

    def local(i):
        n = nodes[i]
        m = np.eye(4)
        if "matrix" in n:
            return np.array(n["matrix"], np.float64).reshape(4, 4).T
        m[:3, :3] = q2m(n.get("rotation", [0, 0, 0, 1])) @ np.diag(n.get("scale", [1, 1, 1]))
        m[:3, 3] = n.get("translation", [0, 0, 0])
        return m

    def glob(i):
        return glob(par[i]) @ local(i) if i in par else local(i)

    skin = j["skins"][0]
    joints = skin["joints"]
    G = {k: glob(k) for k in joints}
    byname = {}
    for k in joints:
        nm = nodes[k].get("name", "").split(":")[-1]
        byname[nm] = k
    need = ["LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand", "Hips", "Head"]
    missing = [nm for nm in need if nm not in byname]
    assert not missing, "no " + ", ".join(missing)

    def pos(nm, gg=G):
        return gg[byname[nm]][:3, 3]

    up = pos("Head") - pos("Hips")
    up /= np.linalg.norm(up)
    left = pos("LeftArm") - pos("RightArm")
    left -= np.dot(left, up) * up
    left /= np.linalg.norm(left)
    fwd = np.cross(left, up)
    fwd /= np.linalg.norm(fwd)
    print("up %s, left %s, forward %s" % (np.round(up, 3), np.round(left, 3), np.round(fwd, 3)))

    def subtree(k):
        out = [k]
        for c in nodes[k].get("children", []):
            out += subtree(c)
        return out

    W = {k: np.eye(4) for k in joints}
    G2 = dict(G)
    for side, out_dir in (("Left", left), ("Right", -left)):
        arm, fore, hand = byname[side + "Arm"], byname[side + "ForeArm"], byname[side + "Hand"]

        def move(k0, r):
            t = about(G2[k0][:3, 3], r)
            for k in subtree(k0):
                if k in W:
                    W[k] = t @ W[k]
                    G2[k] = t @ G2[k]

        if drop:
            sh = byname[side + "Shoulder"]
            c = G2[arm][:3, 3] - G2[sh][:3, 3]
            a = math.radians(drop)
            flat = c / np.linalg.norm(c)
            move(sh, arc(flat, flat * math.cos(a) - up * math.sin(a)))
            print("%s: shoulder let down %.0f deg (%.1f cm)" % (side, drop, 100 * np.dot(up, c - (G2[arm][:3, 3] - G2[sh][:3, 3]))))
        d0 = G2[fore][:3, 3] - G2[arm][:3, 3]
        a = math.radians(upper_out)
        d1 = out_dir * math.sin(a) - up * math.cos(a)
        r1 = arc(d0, d1)
        t1 = about(G2[arm][:3, 3], r1)
        for k in subtree(arm):
            if k in W:
                W[k] = t1 @ W[k]
                G2[k] = t1 @ G2[k]
        ix, pk = byname[side + "HandIndex1"], byname[side + "HandPinky1"]
        want = fwd - out_dir * KNUCKLES_IN

        def knuckle_turn(axis):
            axis = axis / np.linalg.norm(axis)
            kn = G2[ix][:3, 3] - G2[pk][:3, 3]
            kn = kn - np.dot(kn, axis) * axis
            wn = want - np.dot(want, axis) * axis
            kn /= np.linalg.norm(kn)
            wn /= np.linalg.norm(wn)
            return math.atan2(np.dot(np.cross(kn, wn), axis), np.dot(kn, wn)), axis

        def turn_about(k0, axis, ang):
            c, s_ = math.cos(ang), math.sin(ang)
            x, y, z = axis
            r = np.array([[c + x * x * (1 - c), x * y * (1 - c) - z * s_, x * z * (1 - c) + y * s_],
                          [y * x * (1 - c) + z * s_, c + y * y * (1 - c), y * z * (1 - c) - x * s_],
                          [z * x * (1 - c) - y * s_, z * y * (1 - c) + x * s_, c + z * z * (1 - c)]])
            t = about(G2[k0][:3, 3], r)
            for k in subtree(k0):
                if k in W:
                    W[k] = t @ W[k]
                    G2[k] = t @ G2[k]

        ang, ax = knuckle_turn(G2[fore][:3, 3] - G2[arm][:3, 3])
        turn_about(arm, ax, ang * TWIST_SHOULDER)
        print("%s: palms turned %.0f deg about the arm, %.0f at the shoulder" % (side, math.degrees(ang), math.degrees(ang * TWIST_SHOULDER)))
        e0 = G2[hand][:3, 3] - G2[fore][:3, 3]
        e1 = e0 / np.linalg.norm(e0) * math.cos(math.radians(ELBOW_BEND)) + fwd * math.sin(math.radians(ELBOW_BEND))
        r2 = arc(e0, e1)
        t2 = about(G2[fore][:3, 3], r2)
        for k in subtree(fore):
            if k in W:
                W[k] = t2 @ W[k]
                G2[k] = t2 @ G2[k]
        ang2, ax2 = knuckle_turn(G2[hand][:3, 3] - G2[fore][:3, 3])
        turn_about(fore, ax2, ang2)
        print("%s: and %.0f deg in the forearm" % (side, math.degrees(ang2)))
        if curl:
            # (the palm's side: for the left hand, the line across the knuckles x the way the fingers go)
            def tip(nm):
                q = [byname[side + "Hand" + nm + str(n)] for n in (1, 2, 3)]
                return q, (lambda v: v / np.linalg.norm(v))(G2[q[2]][:3, 3] - G2[q[0]][:3, 3])
            mid = tip("Middle")[1]
            kn = G2[byname[side + "HandPinky1"]][:3, 3] - G2[byname[side + "HandIndex1"]][:3, 3]
            palm = np.cross(kn, mid) * (1.0 if side == "Left" else -1.0)
            palm /= np.linalg.norm(palm)
            for nm, deg in CURL.items():
                q, f = tip(nm)
                f1 = f - np.dot(f, palm) * palm
                m1 = mid - np.dot(mid, palm) * palm
                f1, m1 = f1 / np.linalg.norm(f1), m1 / np.linalg.norm(m1)
                together = f1 * (1 - TOGETHER) + m1 * TOGETHER
                move(q[0], arc(f1, together))
                for k0, d in zip(q, deg):
                    ax = np.cross(tip(nm)[1], palm)
                    turn_about(k0, ax / np.linalg.norm(ax), math.radians(d * curl))
            q, f = tip("Thumb")
            g = tip("Index")[1]
            move(q[0], arc(f, f * (1 - THUMB_IN) + g * THUMB_IN))
            print("%s: fingers curled, palm faces %s" % (side, np.round(palm, 2)))
        print("%s: upper arm %s -> %s (%.0f deg), forearm bent %.0f deg" % (side, np.round(d0 / np.linalg.norm(d0), 2), np.round(d1, 2),
              math.degrees(math.acos(np.clip(np.dot(d0 / np.linalg.norm(d0), d1), -1, 1))), ELBOW_BEND))

    ibm = get(skin["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)
    # (each joint's skinning matrix as the file binds it, and as posed)
    S0 = np.stack([G[k] @ ibm[n] for n, k in enumerate(joints)])
    dev = max(np.abs(S0[n] - np.eye(4)).max() for n in range(len(joints)))
    print("bind against rest: largest difference %.2g" % dev)
    S1 = np.stack([W[k] @ S0[n] for n, k in enumerate(joints)])

    for mesh_node in [n for n in nodes if "mesh" in n and n.get("skin") == 0]:
        for prim in j["meshes"][mesh_node["mesh"]]["primitives"]:
            at = prim["attributes"]
            P = get(at["POSITION"])
            J = get(at["JOINTS_0"]).astype(np.int64)
            Wt = get(at["WEIGHTS_0"])
            Wt = Wt / np.maximum(Wt.sum(1, keepdims=True), 1e-9)
            M = np.einsum("vk,vkab->vab", Wt, S1[J])
            P1 = np.einsum("vab,vb->va", M[:, :3, :3], P) + M[:, :3, 3]
            put(at["POSITION"], P1)
            a = j["accessors"][at["POSITION"]]
            a["min"] = P1.min(0).tolist()
            a["max"] = P1.max(0).tolist()
            if "NORMAL" in at:
                N = get(at["NORMAL"])
                N1 = np.einsum("vab,vb->va", M[:, :3, :3], N)
                N1 /= np.maximum(np.linalg.norm(N1, axis=1, keepdims=True), 1e-9)
                put(at["NORMAL"], N1)
            if "TANGENT" in at:
                T = get(at["TANGENT"])
                T1 = np.einsum("vab,vb->va", M[:, :3, :3], T[:, :3])
                T1 /= np.maximum(np.linalg.norm(T1, axis=1, keepdims=True), 1e-9)
                put(at["TANGENT"], np.concatenate([T1, T[:, 3:]], 1))
            moved = np.linalg.norm(P1 - P, axis=1)
            print("mesh: %d vertices, %d moved, furthest %.3f" % (len(P), int((moved > 1e-6).sum()), moved.max()))

    # the rest is the pose: each changed joint's own transform, and the binds
    for k in joints:
        if np.allclose(W[k], np.eye(4)):
            continue
        p = par.get(k)
        lp = np.linalg.inv(G2[p]) @ G2[k] if p is not None else G2[k]
        sc = np.linalg.norm(lp[:3, :3], axis=0)
        n = nodes[k]
        n.pop("matrix", None)
        n["translation"] = lp[:3, 3].tolist()
        n["rotation"] = m2q(lp[:3, :3] / sc).tolist()
        if not np.allclose(sc, 1.0, atol=1e-4):
            n["scale"] = sc.tolist()
    # (the mesh is now as the rest shows it, so each bind is its joint's rest
    # undone; a pose then moves it exactly as the file's own bind did)
    ibm2 = np.stack([np.linalg.inv(G2[k]) for k in joints])
    put(skin["inverseBindMatrices"], ibm2.transpose(0, 2, 1))

    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    body = bytes(binc)
    total = 12 + 8 + len(js) + 8 + len(body) + len(rest_tail)
    with open(out, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total))
        f.write(struct.pack("<I4s", len(js), b"JSON"))
        f.write(js)
        f.write(struct.pack("<I4s", len(body), b"BIN\0"))
        f.write(body)
        f.write(rest_tail)
    print("written", out)


if __name__ == "__main__":
    main()

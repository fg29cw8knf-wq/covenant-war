#!/usr/bin/env python3
"""Keeps a creature's own clips on the ground: for each clip, how far below
the floor (y 0, where it stands at rest) its skin goes at any moment, and
with --fix the whole creature lifted by that much, frame by frame, on the
node its clips already move it by (a Tripo export's tripo::Root, squared off
by tools/glb_flatten_rig.py). creature_clips.py's `plant` does the same for
the clips Claude makes by hand; this one is for the clips that come with a
model (30 November, the Dreamfox's, made through ChatGPT: its idle bobs the
whole fox, paws and all, a centimetre under the card at the bottom of each
breath, and its rest and defeat drop the body 19 cm).

    python3 tools/plant_clips.py in.glb                 # report only
    python3 tools/plant_clips.py in.glb out.glb --fix [--node tripo::Root]

Run it after glb_flatten_rig.py (the lift goes straight up in the model's
own frame, so the node it's put on must have nothing turned above it) and
before glb_weld.py / split_creature.py. The skin is worked out as glTF draws
it (each joint's world matrix times its inverse bind) at 30 frames a second
and at every key, on every vertex low at rest and one in four of the rest.
New keys are added to the end of the buffer; glb_compact.py drops the old.
"""
import json, os, struct, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rig_character import acc  # noqa: E402

FPS = 30.0
SLACK = 0.0005   # (half a millimetre under is the floor's own rounding)


def qmat(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def sample(times, vals, interp, t, rot):
    if len(times) == 1 or t <= times[0]:
        return vals[0]
    if t >= times[-1]:
        return vals[-1]
    k = int(np.searchsorted(times, t) - 1)
    if interp == "STEP":
        return vals[k]
    f = (t - times[k]) / max(1e-9, times[k + 1] - times[k])
    a, b = vals[k], vals[k + 1]
    if rot:
        if np.dot(a, b) < 0:
            b = -b
        q = a * (1 - f) + b * f
        return q / np.linalg.norm(q)
    return a * (1 - f) + b * f


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    fix = "--fix" in sys.argv
    node_name = "tripo::Root"
    if "--node" in sys.argv:
        node_name = sys.argv[sys.argv.index("--node") + 1]
        args = [a for a in args if a != node_name]
    src = args[0]
    dst = args[1] if len(args) > 1 else None
    b = open(src, "rb").read()
    off, chunks = 12, []
    while off < len(b):
        cl, ct = struct.unpack_from("<II", b, off)
        chunks.append([ct, bytearray(b[off + 8:off + 8 + cl])])
        off += 8 + cl
    j = json.loads(bytes(chunks[0][1]))
    binc = chunks[1][1]
    nodes = j["nodes"]
    parent = {c: i for i, n in enumerate(nodes) for c in n.get("children", [])}
    order = []
    def walk(i):
        order.append(i)
        for c in nodes[i].get("children", []):
            walk(c)
    for r in j["scenes"][j.get("scene", 0)]["nodes"]:
        walk(r)
    rest = {}
    for i, n in enumerate(nodes):
        assert "matrix" not in n or "skin" in n, "%s: node %s has a matrix (run glb_trs.py first)" % (src, n.get("name"))
        rest[i] = (np.array(n.get("translation", [0, 0, 0]), float), np.array(n.get("rotation", [0, 0, 0, 1]), float),
                   np.array(n.get("scale", [1, 1, 1]), float))
    mesh_node = next(i for i, n in enumerate(nodes) if "skin" in n and "mesh" in n)
    prim = j["meshes"][nodes[mesh_node]["mesh"]]["primitives"][0]
    at = prim["attributes"]
    P = acc(j, binc, at["POSITION"]).astype(np.float64)
    JN = acc(j, binc, at["JOINTS_0"]).astype(np.int64)
    WT = acc(j, binc, at["WEIGHTS_0"]).astype(np.float64)
    skin = j["skins"][nodes[mesh_node]["skin"]]
    joints = skin["joints"]
    ibm = acc(j, binc, skin["inverseBindMatrices"]).astype(np.float64).reshape(-1, 4, 4).transpose(0, 2, 1)

    def world_of(local):
        W = {}
        for i in order:
            t, q, s = local[i]
            m = np.eye(4)
            m[:3, :3] = qmat(q) * s
            m[:3, 3] = t
            W[i] = W[parent[i]] @ m if i in parent else m
        return W

    # the floor: the skin's lowest point at rest, as the game measures it
    W0 = world_of(rest)
    def skinned_y(W, sel):
        S = np.stack([W[ji] @ ibm[k] for k, ji in enumerate(joints)])
        a = S[:, 1, :3]
        c = S[:, 1, 3]
        y = np.zeros(int(sel.sum()))
        Ps, Js, Ws = P[sel], JN[sel], WT[sel] / np.maximum(WT[sel].sum(1, keepdims=True), 1e-9)
        for q in range(4):
            y += Ws[:, q] * (np.einsum("ij,ij->i", a[Js[:, q]], Ps) + c[Js[:, q]])
        return y
    y_rest = skinned_y(W0, np.ones(len(P), bool))
    floor = float(y_rest.min())
    low = y_rest < floor + 0.15 * (y_rest.max() - floor)
    sel = low | (np.arange(len(P)) % 4 == 0)
    print("%s: floor at %.4f (rest); %d of %d vertices watched" % (src, floor, int(sel.sum()), len(P)))

    root = next((i for i, n in enumerate(nodes) if n.get("name") == node_name), None)
    assert root is not None, "no node named %s" % node_name
    up_frame = W0[parent[root]] if root in parent else np.eye(4)
    assert np.allclose(up_frame[:3, :3], np.eye(3), atol=1e-5), "%s has a turn above it" % node_name

    new_bin = bytearray(binc)
    def add(arr, typ):
        while len(new_bin) % 4:
            new_bin.append(0)
        j["bufferViews"].append({"buffer": 0, "byteOffset": len(new_bin), "byteLength": arr.nbytes})
        new_bin.extend(arr.astype("<f4").tobytes())
        a = {"bufferView": len(j["bufferViews"]) - 1, "componentType": 5126, "count": len(arr), "type": typ}
        if typ == "SCALAR":
            a["min"], a["max"] = [float(arr.min())], [float(arr.max())]
        j["accessors"].append(a)
        return len(j["accessors"]) - 1

    worst = 0.0
    for anim in j.get("animations", []):
        tracks = {}
        times_all = []
        for ch in anim["channels"]:
            smp = anim["samplers"][ch["sampler"]]
            ti = acc(j, binc, smp["input"]).astype(np.float64).ravel()
            vals = acc(j, binc, smp["output"]).astype(np.float64)
            tracks[(ch["target"]["node"], ch["target"]["path"])] = (ti, vals, smp.get("interpolation", "LINEAR"))
            times_all.append(ti)
        end = max(float(t.max()) for t in times_all)
        ts = np.unique(np.concatenate([np.arange(0.0, end + 1e-6, 1.0 / FPS), np.concatenate(times_all)]))
        lifts = np.zeros(len(ts))
        for fi, t in enumerate(ts):
            local = dict(rest)
            for (nd, path), (ti, vals, ip) in tracks.items():
                if path not in ("translation", "rotation", "scale"):
                    continue
                v = sample(ti, vals, ip, t, path == "rotation")
                tt, qq, ss = local[nd]
                local[nd] = (v, qq, ss) if path == "translation" else ((tt, v, ss) if path == "rotation" else (tt, qq, v))
            y = skinned_y(world_of(local), sel)
            lifts[fi] = max(0.0, floor - float(y.min()) - SLACK)
        worst = max(worst, lifts.max())
        print("  %-10s %5.2f s: lowest %+.1f cm against the floor%s" % (
            anim.get("name"), end, -lifts.max() * 100, "" if lifts.max() > 0 else " (on it)"))
        if not fix or lifts.max() <= 0:
            continue
        # the lift on the node's translation, keyed at every sampled time
        key = (root, "translation")
        if key in tracks:
            ti, vals, ip = tracks[key]
            base = np.array([sample(ti, vals, ip, t, False) for t in ts])
        else:
            base = np.tile(rest[root][0], (len(ts), 1))
        base[:, 1] += lifts
        ia = add(ts.astype(np.float32), "SCALAR")
        oa = add(base.astype(np.float32), "VEC3")
        smp = {"input": ia, "output": oa, "interpolation": "LINEAR"}
        hit = [ch for ch in anim["channels"] if ch["target"].get("node") == root and ch["target"]["path"] == "translation"]
        if hit and sum(1 for ch in anim["channels"] if ch["sampler"] == hit[0]["sampler"]) == 1:
            anim["samplers"][hit[0]["sampler"]] = smp   # (its old keys left for glb_compact.py to drop)
        else:
            anim["samplers"].append(smp)
            if hit:
                hit[0]["sampler"] = len(anim["samplers"]) - 1
            else:
                anim["channels"].append({"sampler": len(anim["samplers"]) - 1, "target": {"node": root, "path": "translation"}})
        print("    lifted up to %.1f cm" % (lifts.max() * 100))
    if not fix:
        return
    j["buffers"][0]["byteLength"] = len(new_bin)
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    while len(new_bin) % 4:
        new_bin.append(0)
    body = struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(new_bin), 0x004E4942) + bytes(new_bin)
    open(dst, "wb").write(struct.pack("<III", 0x46546C67, 2, 12 + len(body)) + body)
    print("wrote %s (the worst %.1f cm)" % (dst, worst * 100))


if __name__ == "__main__":
    main()

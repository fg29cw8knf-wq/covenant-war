"""Turns a skinned model about Y to face +Z, as the game's creatures do (27
December: the new Blazehound came facing +X and lunged past its opponent). The
mesh, its inverse binds and the root joint, with the root's clip keys, turn
together, so nothing else changes. Run it after glb_flatten_rig.py (the nodes
above the skeleton at the identity) and before split_creature.py.

  python3 tools/glb_turn.py in.glb out.glb -90      (-90: +X to +Z)
"""
import json, math, struct, sys
import numpy as np

src, dst, deg = sys.argv[1], sys.argv[2], math.radians(float(sys.argv[3]))
raw = bytearray(open(src, "rb").read())
jl = struct.unpack("<I", raw[12:16])[0]
j = json.loads(raw[20:20 + jl])
base = 28 + jl
R = np.array([[math.cos(deg), 0, math.sin(deg)], [0, 1, 0], [-math.sin(deg), 0, math.cos(deg)]])
QY, QW = math.sin(deg / 2), math.cos(deg / 2)
done = set()


def view(i, n):
    a = j["accessors"][i]
    v = j["bufferViews"][a["bufferView"]]
    assert a["componentType"] == 5126 and "byteStride" not in v, "expected tightly packed floats"
    off = base + v.get("byteOffset", 0) + a.get("byteOffset", 0)
    return off, np.frombuffer(bytes(raw[off:off + a["count"] * n * 4]), "<f4").reshape(-1, n).astype(np.float64)


def put(i, off, arr, bounds=False):
    arr = arr.astype("<f4")
    raw[off:off + arr.nbytes] = arr.tobytes()
    if bounds:
        j["accessors"][i]["min"] = arr.min(0).tolist()
        j["accessors"][i]["max"] = arr.max(0).tolist()


def turn_v(i, bounds=False):
    if i in done:
        return
    done.add(i)
    off, a = view(i, 3)
    put(i, off, a @ R.T, bounds)


def turn_q(q):
    x, y, z, w = np.moveaxis(np.asarray(q, np.float64), -1, 0)
    return np.stack([QW * x + QY * z, QW * y + QY * w, QW * z - QY * x, QW * w - QY * y], -1)


for m in j["meshes"]:
    for p in m["primitives"]:
        assert "TANGENT" not in p["attributes"], "tangents aren't turned"
        turn_v(p["attributes"]["POSITION"], True)
        turn_v(p["attributes"]["NORMAL"])
par = {c: i for i, n in enumerate(j["nodes"]) for c in n.get("children", [])}
roots = set()
M = np.eye(4)
M[:3, :3] = R.T
for s in j["skins"]:
    roots |= {k for k in s["joints"] if par.get(k) not in s["joints"]}
    if s["inverseBindMatrices"] not in done:
        done.add(s["inverseBindMatrices"])
        off, a = view(s["inverseBindMatrices"], 16)
        a = np.einsum("nij,jk->nik", a.reshape(-1, 4, 4).transpose(0, 2, 1), M).transpose(0, 2, 1).reshape(-1, 16)
        put(s["inverseBindMatrices"], off, a)
for r in roots:
    up = par.get(r)
    while up is not None:
        n = j["nodes"][up]
        assert "matrix" not in n and n.get("rotation", [0, 0, 0, 1]) == [0, 0, 0, 1], "run glb_flatten_rig.py first"
        up = par.get(up)
    n = j["nodes"][r]
    n["translation"] = (R @ np.array(n.get("translation", [0, 0, 0]))).tolist()
    n["rotation"] = turn_q(n.get("rotation", [0, 0, 0, 1])).tolist()
keys = 0
for a in j.get("animations", []):
    for c in a["channels"]:
        if c["target"].get("node") not in roots or c["target"]["path"] == "scale":
            continue
        i = a["samplers"][c["sampler"]]["output"]
        if i in done:
            continue
        if c["target"]["path"] == "translation":
            turn_v(i)
        else:
            done.add(i)
            off, q = view(i, 4)
            put(i, off, turn_q(q))
        keys += 1
js = json.dumps(j, separators=(",", ":")).encode()
js += b" " * (-len(js) % 4)
body = bytes(raw[base:])
out = struct.pack("<4sII", b"glTF", 2, 28 + len(js) + len(body)) + struct.pack("<I4s", len(js), b"JSON") + js + struct.pack("<I4s", len(body), b"BIN\0") + body
open(dst, "wb").write(out)
print("%s: turned %g degrees, %d joint(s), %d clip tracks" % (dst, float(sys.argv[3]), len(roots), keys))

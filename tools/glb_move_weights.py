"""Moves every weight a skinned model has on one bone to another (27 December,
the Blazehound: Tripo's rig tied 5,400 points over its hips to the root, which
no clip moves, so its rump stood up on its own whenever the rest of it lay
down, sat, fell or jumped).

  python3 tools/glb_move_weights.py in.glb out.glb "tripo::Root" "tripo::Spine_0"
"""
import json, struct, sys
import numpy as np

src, dst, frm, to = sys.argv[1:5]
raw = bytearray(open(src, "rb").read())
jl = struct.unpack("<I", raw[12:16])[0]
j = json.loads(raw[20:20 + jl])
base = 28 + jl
for node in [n for n in j["nodes"] if "mesh" in n and "skin" in n]:
    joints = [j["nodes"][k].get("name", "") for k in j["skins"][node["skin"]]["joints"]]
    a, b = joints.index(frm), joints.index(to)
    for p in j["meshes"][node["mesh"]]["primitives"]:
        acc = j["accessors"][p["attributes"]["JOINTS_0"]]
        bv = j["bufferViews"][acc["bufferView"]]
        dt = {5121: np.uint8, 5123: np.dtype("<u2")}[acc["componentType"]]
        assert "byteStride" not in bv, "expected tightly packed joints"
        off = base + bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
        arr = np.frombuffer(bytes(raw[off:off + acc["count"] * 4 * np.dtype(dt).itemsize]), dt).copy()
        print("%d weights moved from %s to %s" % ((arr == a).sum(), frm, to))
        arr[arr == a] = b
        raw[off:off + arr.nbytes] = arr.tobytes()
open(dst, "wb").write(raw)

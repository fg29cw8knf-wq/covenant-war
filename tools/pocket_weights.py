"""Makes a pocket's patch of cloth follow one bone, so a thing kept in it stays in it
(30 December: Corin's letter hangs on his Spine1 bone, AshfordP1.COAT_LETTER, while his new
vest's patch went half with the bone under it: stood still the letter was in front of the
pocket, talking it was inside it).

  python3 tools/pocket_weights.py MODEL.glb BONE x0,x1,y0,y1,z0 [feather, m]

The box is in metres from the bone, the figure facing +Z (x to its left). Inside it the skin
is the bone's alone, easing back to its own weights over the feather. Rewritten in place.
"""
import json, os, struct, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig_character as rc  # noqa: E402


def main(path, bone, box, feather=0.03):
    x0, x1, y0, y1, z0 = [float(v) for v in box.split(",")]
    feather = float(feather)
    b = bytearray(open(path, "rb").read())
    n = struct.unpack_from("<I", b, 12)[0]
    j, bins = rc.load(path)
    rig = rc.Rig(j, bins)
    at, k = rig.pos(bone), rig.joints.index(rig.by_name[bone])
    start, moved = 28 + n, 0
    for m in j["meshes"]:
        for p in m["primitives"]:
            q = rc.acc(j, bins, p["attributes"]["POSITION"]).astype(float) - at
            J = rc.acc(j, bins, p["attributes"]["JOINTS_0"]).copy()
            W = rc.acc(j, bins, p["attributes"]["WEIGHTS_0"]).astype(float)
            out = np.maximum.reduce([x0 - q[:, 0], q[:, 0] - x1, y0 - q[:, 1], q[:, 1] - y1, np.zeros(len(q))])
            u = np.clip(1 - out / max(feather, 1e-6), 0, 1)
            u = u * u * (3 - 2 * u) * (q[:, 2] > z0)
            for i in np.nonzero(u > 0)[0]:
                w = {}
                for a, c in zip(J[i], W[i]):
                    w[int(a)] = w.get(int(a), 0) + c * (1 - u[i])
                w[k] = w.get(k, 0) + u[i]
                top = sorted(w.items(), key=lambda t: -t[1])[:4]
                top += [(0, 0.0)] * (4 - len(top))
                s = sum(t[1] for t in top)
                J[i], W[i] = [t[0] for t in top], [t[1] / s for t in top]
                moved += 1
            for key, arr in (("JOINTS_0", J), ("WEIGHTS_0", W)):
                a = j["accessors"][p["attributes"][key]]
                bv = j["bufferViews"][a["bufferView"]]
                dt = rc.DT[a["componentType"]]
                v = np.round(arr * np.iinfo(dt).max).astype(dt) if a.get("normalized") and key == "WEIGHTS_0" else arr.astype(dt)
                st = bv.get("byteStride", v.itemsize * 4)
                s0 = start + bv.get("byteOffset", 0) + a.get("byteOffset", 0)
                for i in range(len(v)):
                    b[s0 + i * st:s0 + i * st + v.itemsize * 4] = v[i].tobytes()
    open(path, "wb").write(b)
    print("%d vertices to %s" % (moved, bone))


if __name__ == "__main__":
    main(*sys.argv[1:])

"""Things made in a person's hand (Ned's fiddle and bow, Old Nell's stick), each moving as one
with the hand that has it (1 January; tools/stick_weights.py does it for a stick it can find by
its shape, this for whatever's loose and wholly inside a box).

  python3 tools/hold_rigid.py MODEL.glb LeftHand x0,y0,z0,x1,y1,z1 [RightHand ...]

Boxes in the file's own units, as it stands. Every loose piece wholly inside goes to that bone
alone. In place."""
import os, struct, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig_character as rc  # noqa: E402
from layer_weights import pieces  # noqa: E402


def main(a):
    path = a[0]
    b = bytearray(open(path, "rb").read())
    start = 28 + struct.unpack_from("<I", b, 12)[0]
    j, bins = rc.load(path)
    p = j["meshes"][0]["primitives"][0]
    V = rc.acc(j, bins, p["attributes"]["POSITION"]).astype(float)
    F = rc.acc(j, bins, p["indices"]).astype(int).reshape(-1, 3)
    names = [j["nodes"][k].get("name", "") for k in j["skins"][0]["joints"]]
    c = pieces(V, F)
    lo, hi = np.full((c.max() + 1, 3), 9.0), np.full((c.max() + 1, 3), -9.0)
    np.minimum.at(lo, c, V)
    np.maximum.at(hi, c, V)
    for bone, box in zip(a[1::2], a[2::2]):
        q = np.array([float(v) for v in box.split(",")])
        k = names.index(bone)
        own = np.nonzero(((lo >= q[:3]).all(1) & (hi <= q[3:]).all(1))[c])[0]
        for key, val in (("JOINTS_0", [k, 0, 0, 0]), ("WEIGHTS_0", [1, 0, 0, 0])):
            ac = j["accessors"][p["attributes"][key]]
            bv = j["bufferViews"][ac["bufferView"]]
            dt = np.dtype(rc.DT[ac["componentType"]])
            v = np.array(val, float) * (np.iinfo(dt).max if ac.get("normalized") else 1)
            v = v.astype(dt).tobytes()
            st = bv.get("byteStride", len(v))
            s0 = start + bv.get("byteOffset", 0) + ac.get("byteOffset", 0)
            for i in own:
                b[s0 + i * st:s0 + i * st + len(v)] = v
        print("%s: %d points of %d pieces held, %s to %s" % (bone, len(own), len(set(c[own])), V[own].min(0).round(3), V[own].max(0).round(3)))
    open(path, "wb").write(b)


if __name__ == "__main__":
    main(sys.argv[1:])

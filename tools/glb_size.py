"""Makes a rigged model a different size, all through: its mesh, its bones,
where the bones were bound and where its clips move them.

  python3 tools/glb_size.py <in.glb> <out.glb> <times>

(31 December. A creature on the duel field is made its card's size whatever
its model's, but the scenes put a few of them in the world as they come, a
model's metre a metre: the Lantern Moth in Ashford, the Shieldhound at a
hunter's heel. Tripo makes everything about a metre long, so the new moth
would have been the size of a door. These two are made their old size.)
"""
import json, struct, sys
import numpy as np

src, dst, k = sys.argv[1], sys.argv[2], float(sys.argv[3])
b = open(src, "rb").read()
n = struct.unpack("<I", b[12:16])[0]
j = json.loads(b[20:20 + n])
bin_ = bytearray(b[20 + n + 8:])
done = set()


def scale(i, cols):
    """The given columns of a float accessor, times k (once, however shared)."""
    if i in done:
        return
    done.add(i)
    a = j["accessors"][i]
    assert a["componentType"] == 5126 and "sparse" not in a, a
    v = j["bufferViews"][a["bufferView"]]
    width = {"SCALAR": 1, "VEC3": 3, "MAT4": 16}[a["type"]]
    stride = v.get("byteStride") or width * 4
    at = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    rows = np.ndarray((a["count"], width), "<f4", bin_, at, (stride, 4))
    rows[:, cols] *= k
    for m in ("min", "max"):
        if m in a:
            a[m] = [float(x) * k if c in cols else x for c, x in enumerate(a[m])]


for m in j["meshes"]:
    for p in m["primitives"]:
        scale(p["attributes"]["POSITION"], [0, 1, 2])
for s in j.get("skins", []):
    scale(s["inverseBindMatrices"], [12, 13, 14])
for nd in j["nodes"]:
    assert "matrix" not in nd
    if "translation" in nd:
        nd["translation"] = [x * k for x in nd["translation"]]
for a in j.get("animations", []):
    for c in a["channels"]:
        if c["target"]["path"] == "translation":
            scale(a["samplers"][c["sampler"]]["output"], [0, 1, 2])

js = json.dumps(j, separators=(",", ":")).encode()
js += b" " * (-len(js) % 4)
bin_ += b"\0" * (-len(bin_) % 4)
out = struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(bin_)) + struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(bin_), 0x004E4942) + bytes(bin_)
open(dst, "wb").write(out)
print("%s: %.3f times the size" % (dst.split("/")[-1], k))

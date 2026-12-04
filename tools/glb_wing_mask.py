#!/usr/bin/env python3
"""Mark the glass Unspent Hour's wings in its model, as a vertex colour.

The Hour is one mesh with one material, so the game can't tell its wings from
its glass body without help. This writes COLOR_0 into the .glb: RGB white,
and alpha 1.0 on the wings, BODY_A on everything else. In the game the
material multiplies its alpha by it (vertex_color_use_as_albedo), so the
wings are less see-through than the body, and the Hour's second pass
(DuelField3D.HOUR_SHEEN) reads it to draw the wings' veins.

The wings are told by where they are in the model's own space (Gary's model,
3 December): further than WING_R from the glass's upright axis, and behind
WING_Z (the arms and the face reach forward; the wings sweep back).

    python3 tools/glb_wing_mask.py assets/models/creatures/unspent_hour.glb

Writes the file in place (the model as Gary made it is his upload).
"""
import json
import struct
import sys

import numpy as np

AXIS_Z = 0.137          # the glass's upright axis, in z (x is 0)
# (4 December, evening, the critic's fifth review, 1: it was (0.15, 0.22),
# and the back of the upper bulb, 0.2 out, came in half marked: a jagged band
# across the bulb in the face's close-up. The bulbs reach 0.215.)
WING_R = (0.24, 0.3)    # from the axis: none at the first, all at the second
WING_Z = (0.10, 0.18)   # in front of the first fading out by the second
BODY_A = 0.6


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def main(path):
    b = open(path, "rb").read()
    magic, ver, _ = struct.unpack("<III", b[:12])
    assert magic == 0x46546C67
    jlen, jtype = struct.unpack("<II", b[12:20])
    j = json.loads(b[20:20 + jlen])
    rest = b[20 + jlen:]
    blen, btype = struct.unpack("<II", rest[:8])
    binb = bytearray(rest[8:8 + blen])

    def accessor(i):
        a = j["accessors"][i]
        bv = j["bufferViews"][a["bufferView"]]
        n = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
        assert a["componentType"] == 5126
        off = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = bv.get("byteStride", 0) or 4 * n
        raw = np.frombuffer(bytes(binb), dtype=np.uint8, count=stride * a["count"], offset=off)
        return raw.reshape(a["count"], stride)[:, :4 * n].copy().view(np.float32).reshape(a["count"], n)

    done = 0
    for mesh in j["meshes"]:
        for prim in mesh["primitives"]:
            p = accessor(prim["attributes"]["POSITION"])
            r = np.sqrt(p[:, 0] ** 2 + (p[:, 2] - AXIS_Z) ** 2)
            wing = smooth(WING_R[0], WING_R[1], r) * (1.0 - smooth(WING_Z[0], WING_Z[1], p[:, 2]))
            col = np.ones((len(p), 4), np.float32)
            col[:, 3] = BODY_A + (1.0 - BODY_A) * wing
            while len(binb) % 4:
                binb.append(0)
            off = len(binb)
            binb += col.tobytes()
            j["bufferViews"].append({"buffer": 0, "byteOffset": off, "byteLength": col.nbytes, "target": 34962})
            j["accessors"].append({"bufferView": len(j["bufferViews"]) - 1, "componentType": 5126,
                                   "count": len(p), "type": "VEC4"})
            prim["attributes"]["COLOR_0"] = len(j["accessors"]) - 1
            done += 1
            print("%s: %d of %d vertices are wing" % (mesh.get("name", "?"), int((wing > 0.5).sum()), len(p)))
    while len(binb) % 4:
        binb.append(0)
    j["buffers"][0]["byteLength"] = len(binb)
    js = json.dumps(j, separators=(",", ":")).encode()
    while len(js) % 4:
        js += b" "
    out = struct.pack("<III", magic, ver, 12 + 8 + len(js) + 8 + len(binb))
    out += struct.pack("<II", len(js), 0x4E4F534A) + js
    out += struct.pack("<II", len(binb), 0x004E4942) + bytes(binb)
    open(path, "wb").write(out)
    print("wrote", path, "primitives marked:", done)


if __name__ == "__main__":
    main(sys.argv[1])

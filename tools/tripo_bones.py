"""Tripo3D's own skeleton (its connector's "biped" rig, 30 December 2026: 78 bones,
BoneRoot, Hip, Pelvis, L_Thigh, L_Upperarm, twist and share bones) given the names the
game's people go by, so tools/rig_person.sh can take the file like a Mixamo one.

  python3 tools/tripo_bones.py IN.glb OUT.glb [hips-up]

- the bones are renamed; those the game has no use for (Pelvis, the twists, the elbow
  and knee "share" bones, the eyes) hand their weights to the bones they ride on, the
  share bones half to each side of the joint;
- the figure, which Tripo stands facing +X, is turned to face +Z by a turn on its
  Armature, which tools/glb_bake_turn.py then bakes in;
- the root, which Tripo stands up at the hips, is put on the ground;
- hips-up lifts the hips' joint by that share of the figure's height, everything below and
  above it staying put. Tripo set Corin's level with the tops of his thighs, where the rest
  of the cast's is 3 to 4 cm over them, and Figure3D.sit puts that joint on the seat: he'd
  have sat 3 cm in the air (0.0186 for him; Krell and the Sun Guard need none).
"""
import json, math, struct, sys
import numpy as np

SIDE = {"L": "Left", "R": "Right"}
BONE = {"BoneRoot": "Root", "Hip": "Hips", "Waist": "Spine", "Spine01": "Spine1", "Spine02": "Spine2",
        "NeckTwist01": "Neck", "Head": "Head"}
RIDE = {"Pelvis": [("Hips", 1)], "neutral_bone": [("Spine2", 1)], "NeckTwist02": [("Neck", .5), ("Head", .5)], "FacialBone": [("Head", 1)]}
for s, S in SIDE.items():
    for a, b in (("Clavicle", "Shoulder"), ("Upperarm", "Arm"), ("Forearm", "ForeArm"), ("Hand", "Hand"),
                 ("Thigh", "UpLeg"), ("Calf", "Leg"), ("Foot", "Foot"), ("ToeBase", "ToeBase")):
        BONE["%s_%s" % (s, a)] = S + b
    for a, b in (("Thumb", "Thumb"), ("Index", "Index"), ("Mid", "Middle"), ("Ring", "Ring"), ("Pinky", "Pinky")):
        for k in (1, 2, 3):
            BONE["%s_%s%d" % (s, a, k)] = "%sHand%s%d" % (S, b, k)
    for a, b in (("Upperarm", "Arm"), ("Forearm", "ForeArm"), ("Thigh", "UpLeg"), ("Calf", "Leg")):
        for k in ("01", "02"):
            RIDE["%s_%sTwist%s" % (s, a, k)] = [(S + b, 1)]
    RIDE["%s_ElbowShareBone" % s] = [(S + "Arm", .5), (S + "ForeArm", .5)]
    RIDE["%s_KneeShareBone" % s] = [(S + "UpLeg", .5), (S + "Leg", .5)]
    RIDE["%s_Eye" % s] = [("Head", 1)]


def qmul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return np.array([aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
                     aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz])


def turn(q, v):
    return qmul(qmul(q, np.array([*v, 0.0])), q * np.array([-1, -1, -1, 1]))[:3]


def back(q, v):
    return turn(q * np.array([-1, -1, -1, 1]), v)


def main(src, dst, hips_up=0.0):
    b = open(src, "rb").read()
    n = struct.unpack_from("<I", b, 12)[0]
    j = json.loads(b[20:20 + n])
    binc = bytearray(b[28 + n:28 + n + struct.unpack_from("<I", b, 20 + n)[0]])
    nodes, skin = j["nodes"], j["skins"][0]
    own = [nodes[i]["name"].split("::")[-1].split(":")[-1] for i in skin["joints"]]
    lost = [o for o in own if o not in BONE and o not in RIDE]
    assert not lost, "bones not known: %s" % lost
    keep = [k for k, o in enumerate(own) if o in BONE]
    at = {BONE[own[k]]: q for q, k in enumerate(keep)}
    to = [[(at[BONE[o]], 1.0)] if o in BONE else [(at[x], w) for x, w in RIDE[o]] for o in own]
    to[own.index("BoneRoot")] = [(at["Hips"], 1.0)]   # (what skin the root holds goes with the hips)
    M = np.zeros((len(own), len(keep)))
    for k, t in enumerate(to):
        for q, w in t:
            M[k, q] += w

    def view(i):
        a = j["accessors"][i]
        bv = j["bufferViews"][a["bufferView"]]
        dt = {5126: "<f4", 5123: "<u2", 5121: "u1"}[a["componentType"]]
        nc = {"SCALAR": 1, "VEC4": 4, "MAT4": 16, "VEC2": 2, "VEC3": 3}[a["type"]]
        st = bv.get("byteStride", nc * np.dtype(dt).itemsize)
        s0 = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        raw = np.frombuffer(bytes(binc), np.uint8)[s0:s0 + st * (a["count"] - 1) + nc * np.dtype(dt).itemsize]
        v = np.lib.stride_tricks.as_strided(raw, (a["count"], nc * np.dtype(dt).itemsize), (st, 1)).copy().view(dt).reshape(a["count"], nc)
        return v / np.iinfo(dt).max if a.get("normalized") else v

    def put(arr, ctype, typ):
        while len(binc) % 4:
            binc.append(0)
        j["bufferViews"].append({"buffer": 0, "byteOffset": len(binc), "byteLength": arr.nbytes})
        binc.extend(arr.tobytes())
        j["accessors"].append({"bufferView": len(j["bufferViews"]) - 1, "componentType": ctype, "count": len(arr), "type": typ})
        return len(j["accessors"]) - 1

    for m in j["meshes"]:
        for p in m["primitives"]:
            J, W = view(p["attributes"]["JOINTS_0"]).astype(int), view(p["attributes"]["WEIGHTS_0"]).astype(float)
            full = np.zeros((len(J), len(keep)))
            for c in range(4):
                full += M[J[:, c]] * W[:, c:c + 1]
            o = np.argsort(-full, 1)[:, :4]
            w = np.take_along_axis(full, o, 1)
            w /= np.maximum(w.sum(1, keepdims=True), 1e-9)
            o[w <= 0] = 0
            p["attributes"]["JOINTS_0"] = put(o.astype("<u2"), 5123, "VEC4")
            p["attributes"]["WEIGHTS_0"] = put(w.astype("<f4"), 5126, "VEC4")
            for key, typ in (("POSITION", "VEC3"), ("NORMAL", "VEC3"), ("TEXCOORD_0", "VEC2")):   # (tightly packed, as the next tools read them)
                v = view(p["attributes"][key]).astype("<f4")
                p["attributes"][key] = put(v, 5126, typ)
                if key == "POSITION":
                    j["accessors"][-1].update(min=v.min(0).tolist(), max=v.max(0).tolist())
    ibm = view(skin["inverseBindMatrices"])[keep].astype("<f4")
    hips_up = float(hips_up)
    # a kept bone that hung from a dropped one (Head from the neck's twist, the thighs from the
    # Pelvis) hangs from the next kept bone up instead, standing where it stood
    kept = {skin["joints"][k] for k in keep}
    parent = {c: i for i, n_ in enumerate(nodes) for c in n_.get("children", [])}
    for i in sorted(kept):
        t, r = np.array(nodes[i].get("translation", [0, 0, 0]), float), np.array(nodes[i].get("rotation", [0, 0, 0, 1]), float)
        p = parent[i]
        if p in kept or p not in skin["joints"]:
            continue
        nodes[p]["children"].remove(i)
        while p in skin["joints"] and p not in kept:
            pr = np.array(nodes[p].get("rotation", [0, 0, 0, 1]), float)
            t = np.array(nodes[p].get("translation", [0, 0, 0]), float) + turn(pr, t)
            r = qmul(pr, r)
            p = parent[p]
        nodes[i]["translation"], nodes[i]["rotation"] = t.tolist(), (r / np.linalg.norm(r)).tolist()
        nodes[p].setdefault("children", []).append(i)
    # Tripo's root stands up at the hips; the game's is on the ground under them, the hips'
    # own height all in the hips (Figure3D reads a figure's size off it)
    g, h = skin["joints"][own.index("BoneRoot")], skin["joints"][own.index("Hip")]
    gr, gt = np.array(nodes[g].get("rotation", [0, 0, 0, 1]), float), np.array(nodes[g].get("translation", [0, 0, 0]), float)
    assert nodes[g]["children"] == [h], "expected only the hips on the root"
    nodes[h]["translation"] = (gt + turn(gr, np.array(nodes[h].get("translation", [0, 0, 0]), float))).tolist()
    nodes[h]["rotation"] = qmul(gr, np.array(nodes[h].get("rotation", [0, 0, 0, 1]), float)).tolist()
    nodes[g].update(translation=[0, 0, 0], rotation=[0, 0, 0, 1])
    ibm[at["Root"]] = np.eye(4).reshape(-1)
    if hips_up:
        up, chain = np.array([0, hips_up, 0.0]), []
        p = parent[h]
        while p is not None:
            chain.append(p)
            p = parent.get(p)
        for q in reversed(chain):      # the lift in the hips' parent's frame, then in the hips' own
            up = back(np.array(nodes[q].get("rotation", [0, 0, 0, 1]), float), up)
        nodes[h]["translation"] = (np.array(nodes[h].get("translation", [0, 0, 0]), float) + up).tolist()
        own_up = back(np.array(nodes[h].get("rotation", [0, 0, 0, 1]), float), up)
        for c in nodes[h]["children"]:
            nodes[c]["translation"] = (np.array(nodes[c].get("translation", [0, 0, 0]), float) - own_up).tolist()
        m = ibm[at["Hips"]].reshape(4, 4).T
        m[:3, 3] -= own_up
        ibm[at["Hips"]] = m.T.reshape(-1)
    skin["inverseBindMatrices"] = put(ibm, 5126, "MAT4")
    for k, i in enumerate(skin["joints"]):
        nodes[i]["name"] = BONE.get(own[k], own[k])
    skin["joints"] = [skin["joints"][k] for k in keep]
    skin.pop("skeleton", None)
    top = [i for i in j["scenes"][j.get("scene", 0)]["nodes"]]
    assert len(top) == 1 and "rotation" not in nodes[top[0]], "expected one plain node over the rig"
    nodes[top[0]]["rotation"] = [0, -math.sin(math.pi / 4), 0, math.cos(math.pi / 4)]
    while len(binc) % 4:
        binc.append(0)
    j["buffers"][0]["byteLength"] = len(binc)
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    with open(dst, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binc)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(binc), 0x004E4942) + binc)
    print("%d bones to %d" % (len(own), len(keep)))


if __name__ == "__main__":
    main(*sys.argv[1:4])

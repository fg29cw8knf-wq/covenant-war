"""A bare forearm that starts inside a rolled sleeve is an open tube. Riding on
the forearm, its open end swung out of the sleeve behind the elbow as the arm
bent, and showed its dark inside (1 January 2027: Tam, as he hands the loaf
over). The end of the tube now keeps with the upper arm, and the bend is in
the few centimetres below it.

  python3 tools/people/sleeve_arm.py assets/models/characters/tam.glb [...]
"""
import json, struct, sys
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

T = {5126: "<f4", 5125: "<u4", 5123: "<u2", 5121: "u1"}
K = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
for path in sys.argv[1:]:
    raw = bytearray(open(path, "rb").read()); l = struct.unpack("<I", raw[12:16])[0]; j = json.loads(raw[20:20 + l]); base = 28 + l
    def acc(i):
        a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; k = K[a["type"]]
        assert "byteStride" not in v or v["byteStride"] == k * np.dtype(T[a["componentType"]]).itemsize, "interleaved"
        return np.frombuffer(raw, T[a["componentType"]], a["count"] * k, base + v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, k)
    sk = j["skins"][0]; names = [j["nodes"][i].get("name") for i in sk["joints"]]
    ib = acc(sk["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1); head = {b: np.linalg.inv(ib[i])[:3, 3] for i, b in enumerate(names)}
    for m in j["meshes"]:
        for p in m["primitives"]:
            A = p["attributes"]; P = acc(A["POSITION"]); J = acc(A["JOINTS_0"]); W = acc(A["WEIGHTS_0"]); F = acc(p["indices"]).reshape(-1, 3).astype(int)
            assert W.dtype == np.float32, "weights aren't floats"
            _, w = np.unique(np.round(P * 1e5).astype(int), axis=0, return_inverse=True); w = w.reshape(-1); n = w.max() + 1; G = w[F]
            _, lab = connected_components(coo_matrix((np.ones(len(G) * 2), (np.r_[G[:, 0], G[:, 1]], np.r_[G[:, 1], G[:, 2]])), (n, n)), False); vc = lab[w]
            e, ct = np.unique(np.sort(np.r_[G[:, [0, 1]], G[:, [1, 2]], G[:, [2, 0]]], 1), axis=0, return_counts=True)
            edge = np.zeros(n, bool); edge[e[ct == 1].ravel()] = True; edge = edge[w]
            J2, W2 = J.copy(), W.copy()
            for s in ("Left", "Right"):
                fi, ui = names.index(s + "ForeArm"), names.index(s + "Arm"); el, hand = head[s + "ForeArm"], head[s + "Hand"]
                ax = (hand - el) / np.linalg.norm(hand - el); t = (P - el) @ ax; r = np.linalg.norm(P - el - np.outer(t, ax), axis=1)
                wf = (W * (J == fi)).sum(1)
                for c in np.unique(vc[wf > 0.9]):
                    q = vc == c; rim = q & edge & (np.abs(t) < 0.12) & (r < 0.12)
                    if t[q].max() < 0.3 or t[q].min() < -0.15 or rim.sum() < 6:
                        continue
                    a = t[rim].max() + 0.005; up = q & (t < a + 0.065)
                    x = np.clip((t[up] - a) / 0.065, 0, 1); f = x * x * (3 - 2 * x)
                    J2[up] = [ui, fi, 0, 0]; W2[up] = np.c_[1 - f, f, np.zeros((len(f), 2))]
                    print(path.split("/")[-1], s, "the tube's end at %.3f, %d points keep with the upper arm, %d between" % (a, (f == 0).sum(), ((f > 0) & (f < 1)).sum()))
            for i, arr in ((A["JOINTS_0"], J2), (A["WEIGHTS_0"], W2)):
                a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; o = base + v.get("byteOffset", 0) + a.get("byteOffset", 0); b = arr.tobytes(); raw[o:o + len(b)] = b
    open(path, "wb").write(raw)

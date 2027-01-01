"""A shawl, and the fringe on it, moving as wool does (1 January, Old Nell's: Tripo gave its front
edge to her arm and its middle to her ribs a finger's breadth apart, so it tore open as she moved
and her dress came through; and each tassel was shared out along its length).

  python3 tools/shawl_weights.py MODEL.glb --at X,Y,Z [--rounds 80] [--strand 700] [--arm 0.35]
                                 [--front 0.02] [--near 0.10,0.20] [--middle 0.0]

The piece of the model nearest --at is the shawl. Its weights are let run into each other across it
(--rounds times over; the two sides of it together), the arms having no more than --arm of it
anywhere and, in front (further forward than --front), none of it nearer her middle than the first of
--near and all they had from the second out. Every loose piece of fewer than --strand triangles that
touches it is a tassel: it moves as one with the place it hangs from. In place, in the file's units.
Then tools/layer_weights.py, for what's under it."""
import os, struct, sys
import numpy as np
from scipy.sparse import coo_matrix, diags
from scipy.spatial import cKDTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig_character as rc  # noqa: E402
from layer_weights import pieces, pack  # noqa: E402


def main(a):
    o = lambda k, d: a[a.index(k) + 1] if k in a else d  # noqa: E731
    path = a[0]
    b = bytearray(open(path, "rb").read())
    start = 28 + struct.unpack_from("<I", b, 12)[0]
    j, bins = rc.load(path)
    p = j["meshes"][0]["primitives"][0]
    V = rc.acc(j, bins, p["attributes"]["POSITION"]).astype(float)
    J = rc.acc(j, bins, p["attributes"]["JOINTS_0"]).astype(int)
    W = rc.acc(j, bins, p["attributes"]["WEIGHTS_0"]).astype(float)
    W /= W.sum(1, keepdims=True)
    F = rc.acc(j, bins, p["indices"]).astype(int).reshape(-1, 3)
    names = [j["nodes"][k].get("name", "") for k in j["skins"][0]["joints"]]
    X = np.zeros((len(V), len(names)))
    for k in range(4):
        np.add.at(X, (np.arange(len(V)), J[:, k]), W[:, k])
    c, used = pieces(V, F), np.zeros(len(V), bool)
    used[F.ravel()] = True
    size = np.bincount(c[F[:, 0]], minlength=c.max() + 1)
    at = np.array([float(v) for v in o("--at", "0,0,0").split(",")])
    big = np.nonzero(used & (size[c] >= 1000))[0]
    me = c[big[np.argmin(np.linalg.norm(V[big] - at, axis=1))]]
    s = np.nonzero((c == me) & used)[0]
    arm = [i for i, n in enumerate(names) if n.startswith(("Left", "Right")) and not n.endswith("Shoulder") and "Leg" not in n and "Foot" not in n and "Toe" not in n]
    leg = [i for i, n in enumerate(names) if "Leg" in n or "Foot" in n or "Toe" in n]
    Y = X[s].copy()
    Y[:, names.index("Hips")] += Y[:, leg].sum(1)
    Y[:, leg] = 0
    had = Y[:, arm].sum(1)
    lo, hi = [float(v) for v in o("--near", "0.10,0.20").split(",")]
    u = np.clip((np.abs(V[s, 0] - float(o("--middle", "0"))) - lo) / (hi - lo), 0, 1)
    u = np.where(V[s, 2] > float(o("--front", "0.02")), u * u * (3 - 2 * u), 1.0)
    want = np.minimum(had * u, float(o("--arm", "0.35")))
    sp = names.index("Spine2")
    Y[:, arm] *= (want / np.maximum(had, 1e-9))[:, None]
    Y[:, sp] += 1 - Y.sum(1)
    # (each point and the one over it on the cloth's other side are one place)
    key = np.unique(np.round(V[s] / 0.006), axis=0, return_inverse=True)[1].ravel()
    n = key.max() + 1
    of = np.full(len(V), -1)
    of[s] = key
    f = of[F[c[F[:, 0]] == me]]
    e = np.r_[f[:, :2], f[:, 1:], f[:, [2, 0]]]
    e = e[e[:, 0] != e[:, 1]]
    G = coo_matrix((np.ones(len(e) * 2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), shape=(n, n)).tocsr()
    G.data[:] = 1
    G = diags(1 / np.maximum(np.asarray(G.sum(1)).ravel(), 1)) @ G
    Z = np.zeros((n, X.shape[1]))
    np.add.at(Z, key, Y)
    Z /= np.bincount(key, minlength=n)[:, None]
    for _ in range(int(o("--rounds", "80"))):
        Z = 0.4 * Z + 0.6 * (G @ Z)
    X[s] = Z[key]
    tree, k_, done = cKDTree(V[s]), float(o("--strand", "700")), 0
    changed = [s]
    for q in np.nonzero((size > 0) & (size < k_))[0]:
        v = np.nonzero(c == q)[0]
        d, i = tree.query(V[v], 4)
        if d[:, 0].min() > 0.006:
            continue
        m = d[:, 0] < d[:, 0].min() + 0.004     # where it hangs from
        X[v] = X[s[i[m]]].mean((0, 1))
        changed.append(v)
        done += 1
    ids = np.concatenate(changed)
    print("the shawl: %d points, arms had up to %.2f of it, now %.2f; %d tassels move as one each" % (len(s), had.max(), X[s][:, arm].sum(1).max(), done))
    J2, W2 = pack(X[ids])
    for key_, arr in (("JOINTS_0", J2), ("WEIGHTS_0", W2)):
        ac = j["accessors"][p["attributes"][key_]]
        bv = j["bufferViews"][ac["bufferView"]]
        dt = np.dtype(rc.DT[ac["componentType"]])
        v = np.round(arr * np.iinfo(dt).max).astype(dt) if ac.get("normalized") else arr.astype(dt)
        st = bv.get("byteStride", v.itemsize * 4)
        s0 = start + bv.get("byteOffset", 0) + ac.get("byteOffset", 0)
        for r, i in enumerate(ids):
            b[s0 + i * st:s0 + i * st + v.itemsize * 4] = v[r].tobytes()
    open(path, "wb").write(b)


if __name__ == "__main__":
    main(sys.argv[1:])

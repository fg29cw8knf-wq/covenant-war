"""Makes what's under a model's clothes move with the clothes on top of it, so it never comes
through them (31 December: Corin's shirt went through the front of his vest whenever his arms
hung down. Tripo models a figure's layers, arms out; the shirt's front under the vest was the
shoulders', the vest over it the chest's).

  python3 tools/layer_weights.py MODEL.glb [--deep 0.045] [--from 0.9] [--to 9] [--in 0.0]
                               [--chest 0.13,0.19] [--worn 700] [--stiff 0.12] [--worn-from 0] [--worn-to 1.5] [--dry]

--chest X0,X1: before that, the upper arms let go of the chest: none of it nearer the middle than X0 (m),
as it was from X1 out (his vest's front folded at the armhole; Tripo gave the arms a quarter of it).
--worn N: first, every loose piece of fewer than N triangles (a brace, a buckle, a rosette, a button)
takes the weights of the body or garment it lies on, and one under --stiff metres across moves as one
(Corin's braces went into his vest and came apart at the buckles). --worn-from/--worn-to: only pieces between these heights.
What can't be seen from anywhere as the model stands, and has cloth it can't be seen for less than
--deep metres over it (easing off over the last third), takes that cloth's own weights. --from/--to:
heights (m) to keep to. --in: also this much (m) further in, away from it. In place. --dry: only says
how much it would do. Needs trimesh and embreex. tests/people_check draws every clip: look at the chest.
"""
import os, struct, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig_character as rc  # noqa: E402


def dirs(n):
    i = np.arange(n) + 0.5
    ph, th = np.arccos(1 - 2 * i / n), np.pi * (1 + 5 ** 0.5) * i
    return np.c_[np.cos(th) * np.sin(ph), np.cos(ph), np.sin(th) * np.sin(ph)]


def face_normals(P, F):
    n = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def caster(P, F):
    import trimesh
    from trimesh.ray.ray_pyembree import RayMeshIntersector
    return RayMeshIntersector(trimesh.Trimesh(P, F, process=False))


def seen(P, F, n=96):
    """How many of n ways round each triangle's front can be seen from."""
    fn, c, r, out = face_normals(P, F), P[F].mean(1), caster(P, F), np.zeros(len(F), int)
    for d in dirs(n):
        i = np.nonzero(fn @ d > 0.05)[0]
        out[i] += ~r.intersects_any(c[i] + (fn[i] + d) * 2e-4, np.tile(d, (len(i), 1)))
    return out


def follow(V, N, F, J, W, deep, lo, hi, joints):
    """Each hidden vertex's new weights (dense, its share u of them), from the seen cloth over it."""
    s0 = seen(V, F)
    _, weld = np.unique(np.round(V, 5), axis=0, return_inverse=True)
    weld = weld.ravel()
    most = np.zeros(weld.max() + 1, int)
    np.maximum.at(most, weld[F].ravel(), np.repeat(s0, 3))
    hid = np.nonzero((most[weld] <= 1) & (V[:, 1] > lo) & (V[:, 1] < hi))[0]
    fn, r = face_normals(V, F), caster(V, F)
    nn = np.zeros((len(most), 3))
    np.add.at(nn, weld, N)
    nn /= np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-9)
    D = np.zeros((len(V), joints))
    for k in range(4):
        np.add.at(D, (np.arange(len(V)), J[:, k]), W[:, k])
    new, wsum, near = np.zeros((len(V), joints)), np.zeros(len(V)), np.full(len(V), 9.0)
    ways = dirs(60)
    for d in ways:
        c = nn[weld[hid]] @ d
        i = hid[c > 0.55]
        if not len(i):
            continue
        o = V[i] + nn[weld[i]] * 1e-4
        # (through anything else that's hidden, to the first cloth that's seen)
        for _ in range(4):
            tri, ray, at = r.intersects_id(o, np.tile(d, (len(i), 1)), return_locations=True, multiple_hits=False)
            if not len(tri):
                break
            dist = np.linalg.norm(at - V[i[ray]], axis=1)
            good = (s0[tri] >= 4) & (fn[tri] @ d > 0.1) & (dist < deep)
            g = np.nonzero(good)[0]
            T = F[tri[g]]
            A, B, C = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]
            ar = np.maximum(np.linalg.norm(np.cross(B - A, C - A), axis=1), 1e-12)
            b0 = np.linalg.norm(np.cross(B - at[g], C - at[g]), axis=1) / ar
            b1 = np.linalg.norm(np.cross(C - at[g], A - at[g]), axis=1) / ar
            b2 = np.clip(1 - b0 - b1, 0, 1)
            w = 1.0 / (dist[g] + 0.002) ** 3
            np.add.at(new, i[ray[g]], (D[T[:, 0]] * b0[:, None] + D[T[:, 1]] * b1[:, None] + D[T[:, 2]] * b2[:, None]) * w[:, None])
            np.add.at(wsum, i[ray[g]], w)
            np.minimum.at(near, i[ray[g]], dist[g])
            go = np.nonzero(~good & (dist < deep) & (s0[tri] < 4))[0]
            if not len(go):
                break
            i, o = i[ray[go]], at[go] + d * 2e-4
    # (the copies of one point, at a seam in the picture, go together)
    ws = np.zeros((len(most), joints)); np.add.at(ws, weld, new)
    ss = np.zeros(len(most)); np.add.at(ss, weld, wsum)
    ne = np.full(len(most), 9.0); np.minimum.at(ne, weld, near)
    got = ss[weld] > 0
    out = np.zeros_like(D)
    out[got] = ws[weld][got] / np.maximum(ws[weld][got].sum(1, keepdims=True), 1e-12)
    u = np.where(got, np.clip((deep - ne[weld]) / (deep / 3), 0, 1), 0)
    return D, out, u * u * (3 - 2 * u), nn[weld], s0


def pieces(V, F):
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    _, w = np.unique(np.round(V, 5), axis=0, return_inverse=True)
    w = w.ravel()
    f, n = w[F], w.max() + 1
    g = coo_matrix((np.ones(len(f) * 2), (np.r_[f[:, 0], f[:, 1]], np.r_[f[:, 1], f[:, 2]])), shape=(n, n))
    return connected_components(g, directed=False)[1][w]


def worn(V, F, X, most_t, stiff, top, low, reach=0.05):
    """X with each loose piece's weights taken from the big piece it lies on."""
    from scipy.spatial import cKDTree
    c = pieces(V, F)
    size = np.bincount(c[F[:, 0]], minlength=c.max() + 1)
    big = np.nonzero(size[c] >= most_t)[0]
    tree, X, done, one = cKDTree(V[big]), X.copy(), 0, []
    for k in np.nonzero(size < most_t)[0]:
        v = np.nonzero(c == k)[0]
        if V[v, 1].max() > top or V[v, 1].min() < low:
            continue
        d, i = tree.query(V[v], 6)
        if np.median(d[:, 0]) > reach:
            continue
        w = 1.0 / (d + 0.003) ** 2
        got = (X[big[i]] * (w / w.sum(1, keepdims=True))[:, :, None]).sum(1)
        if np.linalg.norm(np.ptp(V[v], axis=0)) < stiff:
            one.append((v, got.mean(0), V[v].mean(0)))
        X[v] = got
        done += 1
    # (pieces of the same thing, a rosette's button and tails, go with the biggest of them)
    one.sort(key=lambda t: -len(t[0]))
    for q, (v, w, mid) in enumerate(one):
        for v0, w0, mid0 in one[:q]:
            if np.linalg.norm(mid - mid0) < 0.045:
                w = w0
                break
        X[v] = w
    print("%d loose pieces follow what they lie on" % done)
    return X


def pack(X):
    """The four biggest of each vertex's weights: bones, shares."""
    J = np.argsort(-X, axis=1)[:, :4]
    W = np.take_along_axis(X, J, 1)
    return J, W / W.sum(1, keepdims=True)


def main():
    a = sys.argv[1:]
    opt = {"--worn": 0.0, "--stiff": 0.12, "--worn-to": 1.5, "--worn-from": 0.0, "--deep": 0.045, "--from": -9.0, "--to": 9.0, "--in": 0.0}
    for k in opt:
        if k in a:
            opt[k] = float(a[a.index(k) + 1])
    path = a[0]
    b = bytearray(open(path, "rb").read())
    start = 28 + struct.unpack_from("<I", b, 12)[0]
    j, bins = rc.load(path)
    p = j["meshes"][0]["primitives"][0]
    get = lambda k: rc.acc(j, bins, p["attributes"][k])  # noqa: E731
    V, N, J = get("POSITION").astype(float), get("NORMAL").astype(float), get("JOINTS_0").astype(int)
    W = get("WEIGHTS_0").astype(float)
    W /= W.sum(1, keepdims=True)
    F = rc.acc(j, bins, p["indices"]).astype(int).reshape(-1, 3)
    n = len(j["skins"][0]["joints"])
    X = np.zeros((len(V), n))
    for k in range(4):
        np.add.at(X, (np.arange(len(V)), J[:, k]), W[:, k])
    arms = [i for i, k in enumerate(j["skins"][0]["joints"]) if j["nodes"][k].get("name", "").endswith("Arm")]
    first = X.copy()
    if "--chest" in a:
        x0, x1 = [float(v) for v in a[a.index("--chest") + 1].split(",")]
        u = np.clip((np.abs(V[:, 0]) - x0) / (x1 - x0), 0, 1)
        u = u * u * (3 - 2 * u)
        A = np.zeros_like(X)
        A[:, arms] = X[:, arms]
        rest = X - A
        give = A.sum(1) * (1 - u) * (rest.sum(1) > 0.05)
        X = A * (1 - give / np.maximum(A.sum(1), 1e-9))[:, None] + rest * (1 + give / np.maximum(rest.sum(1), 1e-9))[:, None]
    off = np.zeros(len(V))
    for again in range(2 if opt["--worn"] else 1):
        J1, W1 = pack(X)
        D, new, u, nn, _ = follow(V, N, F, J1, W1, opt["--deep"], opt["--from"], opt["--to"], n)
        X = D * (1 - u[:, None]) + new * u[:, None]
        off = np.maximum(off, u)
        if opt["--worn"] and not again:
            X = worn(V, F, X, opt["--worn"], opt["--stiff"], opt["--worn-to"], opt["--worn-from"])
    ids = np.nonzero(np.abs(X - first).sum(1) > 1e-4)[0]
    print("%d of %d vertices changed; by more than a quarter: %d" % (len(ids), len(V), (np.abs(X - first).sum(1) / 2 > 0.25).sum()))
    if "--dry" in a:
        return
    J2, W2, V2 = J.copy(), W.copy(), V.copy()
    J2[ids], W2[ids] = pack(X[ids])
    V2[ids] -= nn[ids] * opt["--in"] * off[ids][:, None]
    for key, arr in (("JOINTS_0", J2), ("WEIGHTS_0", W2)) + ((("POSITION", V2),) if opt["--in"] else ()):
        ac = j["accessors"][p["attributes"][key]]
        bv = j["bufferViews"][ac["bufferView"]]
        dt = np.dtype(rc.DT[ac["componentType"]])
        v = np.round(arr * np.iinfo(dt).max).astype(dt) if ac.get("normalized") and key == "WEIGHTS_0" else arr.astype(dt)
        st = bv.get("byteStride", v.itemsize * v.shape[1])
        s0 = start + bv.get("byteOffset", 0) + ac.get("byteOffset", 0)
        for i in ids:
            b[s0 + i * st:s0 + i * st + v.itemsize * v.shape[1]] = v[i].tobytes()
    open(path, "wb").write(b)


if __name__ == "__main__":
    main()

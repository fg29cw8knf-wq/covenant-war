#!/usr/bin/env python3
"""The hooded figure's arms, remade (30 November, Gary: "Shard hunter arms
are still weird and deformed").

Gary's model (assets/models/characters/shard_hunter.glb, Tripo Smart Mesh)
was made with its arms down inside its robe. Each arm is a piece of its own,
about 700 corners for the whole of it: a bare grey stick as thick as a broom
handle with a lump for a hand, its fingers one mass. Hanging in the robe it's
all but hidden; put out for the child (WhiteSky.Hunter.reach_for) it's a twig
with a knob on the end, and that's the picture. The robe has no sleeve for
it: the cloth round the arm belongs to the body.

This takes those two pieces out and puts in their place, on the same bones:

  * a sleeve on each arm, shoulder to a hand's breadth past the wrist: wide,
    creased along its length, its cuff torn and a few tatters hanging off
    it. It is painted with the robe's own cloth (a clean stretch of one of
    the robe's panels in the model's picture, CLOTH) and moves with the
    upper arm and the forearm, turning smoothly round the elbow.
    Each corner of it also carries how far it hangs (TEXCOORD_1.x, m: none
    at the shoulder, most at the cuff and its tatters): the game's cloak
    shader (ShardSet.cloak_code) lets that much of it fall straight down,
    whichever way the arm is held, the underside of the sleeve most. So an
    arm held out has a deep sleeve hanging under it, and an arm at its side
    has a cuff down over its hand. A shader that doesn't know of it (the
    people's own, in the village) shows a plain sleeve.
  * a hand: long, gaunt, open, four fingers in three joints and a thumb,
    made as one smooth skin (a distance field, polygonised, as the child's
    hand is: tools/make_small_hand.py), with a thin wrist going up into the
    sleeve. It's as dark as the inside of the hood (DARK, a patch of the
    model's picture): a hand of the same nothing. It moves whole with the
    hand's bone (its finger bones lie in a heap at the wrist in this rig,
    and the game keeps them still: Figure3D.keep_fingers).

Nothing else in the file changes: the robe, its bones, its clips, its
pictures. Every corner made here is marked (TEXCOORD_1.y = 1), so the tool
can be run again on its own output: it takes its own arms out first.

    python3 -I tools/hunter_arms.py IN.glb OUT.glb [--report]
    python3 tools/glb_compact.py OUT.glb OUT.glb      # (drops the old arrays)

After tools/rig_person.sh shard_hunter (a new file of Gary's): run this
again, unless the new model has sleeves of its own.
numpy, scikit-image and fast-simplification (pip).
"""
import json
import struct
import sys

import numpy as np
from skimage import measure

# where on the model's picture the new cloth and skin are taken from: [u0,
# v0, u1, v1] (the picture's own, v down). CLOTH: the largest clean rectangle
# inside each of nine of the robe's biggest panels, lighter and darker, a
# strip of the sleeve painted from one of them (the rectangle's long side
# down the strip, so the cloth's grain runs down the sleeve). DARK: a patch
# as dark as the hood's inside.
CLOTH = [
    (0.2334, 0.6402, 0.3511, 0.6640), (0.1397, 0.5650, 0.2173, 0.5883), (0.0454, 0.4434, 0.1416, 0.4599),
    (0.0786, 0.4883, 0.1572, 0.5053), (0.4619, 0.8745, 0.4785, 0.9609), (0.4063, 0.5909, 0.4248, 0.6757),
    (0.0235, 0.7832, 0.0322, 0.8691), (0.3706, 0.4429, 0.4536, 0.4526), (0.5230, 0.5850, 0.5337, 0.6464),
]
DARK = (0.0668, 0.5414, 0.0738, 0.5484)

SEG = 16                 # corners round the sleeve's lining
STRIPS = 18              # strips of cloth round each sleeve
HAND_TRIS = 5200         # triangles in a hand, once thinned
HAND_SIZE = 1.12         # the hand, of the size it's drawn at below (a long hand on a figure 2.3 m tall)
STEP = 0.022             # between its rings (m)
CT = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


# ------------------------------------------------------------------ the file ---

def load(path):
    d = open(path, "rb").read()
    jl = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + jl])
    off = 20 + jl
    bl = struct.unpack("<I", d[off:off + 4])[0]
    return j, bytearray(d[off + 8:off + 8 + bl])


def acc(j, b, i):
    a = j["accessors"][i]
    bv = j["bufferViews"][a["bufferView"]]
    ct = CT[a["componentType"]]
    n = NC[a["type"]]
    start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    stride = bv.get("byteStride", 0)
    if stride and stride != np.dtype(ct).itemsize * n:
        raise SystemExit("interleaved attributes aren't handled")
    return np.frombuffer(bytes(b[start:start + a["count"] * n * np.dtype(ct).itemsize]), dtype=ct).reshape(a["count"], n).copy()


def add(j, b, arr, typ, ctype, target=None, minmax=False):
    arr = np.ascontiguousarray(arr.astype(CT[ctype]))
    while len(b) % 4:
        b += b"\0"
    view = {"buffer": 0, "byteOffset": len(b), "byteLength": arr.nbytes}
    if target:
        view["target"] = target
    b += arr.tobytes()
    j["bufferViews"].append(view)
    a = {"bufferView": len(j["bufferViews"]) - 1, "componentType": ctype, "count": int(arr.shape[0]), "type": typ}
    if minmax:
        a["min"] = [float(x) for x in arr.min(0)]
        a["max"] = [float(x) for x in arr.max(0)]
    j["accessors"].append(a)
    return len(j["accessors"]) - 1


def save(path, j, b):
    while len(b) % 4:
        b += b"\0"
    j["buffers"] = [{"byteLength": len(b)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * (-len(js) % 4)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(b)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A))
        f.write(js)
        f.write(struct.pack("<II", len(b), 0x004E4942))
        f.write(bytes(b))


def rest_places(j):
    """each joint's name and where it is at rest (the nodes' own transforms)"""
    def qm(q):
        x, y, z, w = q
        return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                         [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                         [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
    parent = {}
    for i, nd in enumerate(j["nodes"]):
        for c in nd.get("children", []):
            parent[c] = i

    def world(n):
        nd = j["nodes"][n]
        m = np.eye(4)
        if "matrix" in nd:
            m = np.array(nd["matrix"], float).reshape(4, 4).T
        else:
            m[:3, :3] = qm(nd.get("rotation", [0, 0, 0, 1])) * np.array(nd.get("scale", [1, 1, 1]), float)
            m[:3, 3] = nd.get("translation", [0, 0, 0])
        return world(parent[n]) @ m if n in parent else m
    sk = j["skins"][0]
    names = [j["nodes"][n].get("name", "") for n in sk["joints"]]
    return names, {nm: world(n)[:3, 3] for nm, n in zip(names, sk["joints"])}


# ------------------------------------------------------------------- helpers ---

def norm(v):
    v = np.asarray(v, float)
    return v / max(np.linalg.norm(v), 1e-12)


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
    return b * (1 - h) + a * h - k * h * (1 - h)


def round_cone(p, a, b, r1, r2):
    """how far p is from a cone with round ends, a (r1) to b (r2)"""
    a = np.asarray(a, float)
    b = np.asarray(b, float)
    ba = b - a
    l2 = float(ba @ ba)
    t = np.clip(((p - a) @ ba) / l2, 0.0, 1.0)
    c = a + t[..., None] * ba
    return np.linalg.norm(p - c, axis=-1) - (r1 + (r2 - r1) * t)


def vertex_normals(p, f):
    n = np.zeros_like(p)
    fn = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]])
    for k in range(3):
        np.add.at(n, f[:, k], fn)
    ln = np.linalg.norm(n, axis=1, keepdims=True)
    return n / np.maximum(ln, 1e-12)


# --------------------------------------------------------------- the sleeve ---

def arm_line(S, E, W):
    """The arm's line at rest, shoulder to just past the wrist, its
    elbow rounded: its points, how far along each is (m), its length, where
    the elbow is along it, the way it runs at each point and a frame carried
    down it without twisting (u out to the side, v across)."""
    f = norm(W - E)
    C = W + f * 0.025
    pts = []
    up_n = max(2, int(np.linalg.norm(E - S) / STEP))
    lo_n = max(2, int(np.linalg.norm(C - E) / STEP))
    for i in range(up_n):
        pts.append(S + (E - S) * i / up_n)
    for i in range(lo_n + 1):
        pts.append(E + (C - E) * i / lo_n)
    pts = np.array(pts)
    for _ in range(3):                      # (the elbow's corner eased)
        q = pts.copy()
        q[1:-1] = pts[1:-1] * 0.5 + (pts[:-2] + pts[2:]) * 0.25
        pts = q
    seg = np.linalg.norm(np.diff(pts, axis=0), axis=1)
    s = np.concatenate([[0.0], np.cumsum(seg)])
    tang = np.gradient(pts, axis=0)
    tang /= np.linalg.norm(tang, axis=1, keepdims=True)
    u = norm(np.cross(tang[0], [0.0, 0.0, 1.0]))
    us, vs = [], []
    for t in tang:
        u = norm(u - t * (u @ t))
        us.append(u)
        vs.append(np.cross(t, u))
    return pts, s, s[-1], np.linalg.norm(E - S), tang, np.array(us), np.array(vs)


def at_line(line, dist):
    """A place `dist` m along the arm's line (past its end: straight on), and
    the frame there."""
    pts, s, L, _, tang, us, vs = line
    if dist >= L:
        return pts[-1] + tang[-1] * (dist - L), tang[-1], us[-1], vs[-1]
    i = int(np.clip(np.searchsorted(s, dist) - 1, 0, len(s) - 2))
    k = (dist - s[i]) / max(s[i + 1] - s[i], 1e-9)
    return pts[i] + (pts[i + 1] - pts[i]) * k, norm(tang[i] + (tang[i + 1] - tang[i]) * k), us[i], vs[i]


def hang_of(k, past):
    """How far the sleeve hangs `k` of the way down the arm (0 the shoulder,
    1 the cuff), `past` m beyond the cuff (m): nothing over the top of the
    upper arm, then more and more to the cuff; a tatter by its own length more."""
    k = np.clip(k, 0.0, 1.0)
    return 0.04 * smooth(0.2, 0.5, k) + 0.15 * smooth(0.45, 1.0, k) + 0.8 * past


def width_of(k):
    """the sleeve's radius `k` of the way down the arm"""
    return 0.058 - 0.008 * smooth(0.0, 0.3, k) + 0.03 * smooth(0.4, 1.0, k)


def lining(line, rng):
    """The sleeve's dark inside: a plain tube round the arm, shoulder to
    cuff, closed over the shoulder, its cuff torn. What's seen of it is the
    dark between the strips of cloth laid over it, and up the open cuff."""
    pts, s, L, _, tang, us, vs = line
    P, AL = [], []
    n_ring = len(pts)
    for i in range(n_ring):
        k = s[i] / L
        r = width_of(k)
        for a in range(SEG):
            th = 6.2832 * a / SEG
            P.append(pts[i] + (us[i] * np.cos(th) + vs[i] * np.sin(th)) * r)
            AL.append(k)
    F = []
    for i in range(n_ring - 1):
        for a in range(SEG):
            b = (a + 1) % SEG
            p00, p01, p10, p11 = i * SEG + a, i * SEG + b, (i + 1) * SEG + a, (i + 1) * SEG + b
            F += [[p00, p10, p11], [p00, p11, p01]]
    last = (n_ring - 1) * SEG
    tear = np.array([rng.uniform(-0.02, 0.02) for a in range(SEG)])
    for a in range(SEG):
        P[last + a] = P[last + a] + tang[-1] * tear[a]
    prev = list(range(SEG))
    for lat in (0.4, 0.75, 1.0):                # (the shoulder end: a round cap)
        ring = []
        for a in range(SEG):
            th = 6.2832 * a / SEG
            ring.append(len(P))
            P.append(pts[0] - tang[0] * 0.058 * np.sin(lat * 1.5708) + (us[0] * np.cos(th) + vs[0] * np.sin(th)) * 0.058 * np.cos(lat * 1.5708))
            AL.append(0.0)
        for a in range(SEG):
            b = (a + 1) % SEG
            F += [[prev[a], ring[b], ring[a]], [prev[a], prev[b], ring[b]]]
        prev = ring
    AL = np.array(AL)
    return np.array(P), np.array(F), AL, hang_of(AL, 0.0)


def strips(line, rng):
    """The sleeve's cloth: STRIPS long ragged strips laid down the arm over
    its lining, as the robe itself is made (layer over layer of torn cloth):
    side by side round it in three layers, each wandering a little, curled
    across, its edges torn, some stopping short of the cuff and some running
    on past it and coming to a point. Each: its corners, triangles, how far
    down the arm each corner is (0..1), how far across the strip (0..1), how
    far it hangs."""
    pts, s, L, _, tang, us, vs = line
    out = []
    ACROSS = 5
    for i in range(STRIPS):
        th0 = 6.2832 * (i + rng.uniform(-0.3, 0.3)) / STRIPS
        layer = i % 3
        lift = 0.006 + 0.008 * layer + rng.uniform(0.0, 0.005)
        # (only what hangs behind the arm as it stands runs on past the
        # cuff: held out, that's the underside of the sleeve, and the hand
        # comes out clear over it. Round the front and the sides it stops
        # short, some of it well short.)
        c0, t0, u0, v0 = at_line(line, L)
        behind = (u0 * np.cos(th0) + v0 * np.sin(th0))[2] < -0.45
        end = L * rng.uniform(0.62, 0.97) + (rng.uniform(0.05, 0.19) if behind and rng.random() < 0.8 else 0.0)
        point = rng.uniform(0.05, 0.16)         # the last of it comes to a point over this (m)
        wide = rng.uniform(1.2, 1.9)            # of its share of the way round
        curl = rng.uniform(-0.006, 0.01)        # its edges lifted off the arm (or tucked in)
        ph = rng.uniform(0, 6.283, 4)
        n = max(5, int(end / (STEP * 0.8)))
        P, AL, AC, PAST = [], [], [], []
        for q in range(n + 1):
            d = end * q / n
            c, t, u, v = at_line(line, d)
            k = d / L
            r = width_of(min(k, 1.0)) + lift + 0.004 * np.sin(k * 9.0 + ph[0])
            th = th0 + 0.22 * np.sin(k * 3.1 + ph[1]) + 0.08 * np.sin(k * 11.0 + ph[2])
            # (narrowing to its torn end, in steps, not a clean point)
            left = (end - d) / point
            half = 3.1416 / STRIPS * wide * min(1.0, 0.1 + 0.9 * np.ceil(min(left, 1.0) * 3.0) / 3.0) * (1.0 if left > 0.02 else 0.35)
            # (its edges torn: each side in and out, not together)
            jag = [1.0 + rng.uniform(-0.3, 0.12), 1.0 + rng.uniform(-0.3, 0.12)]
            for m in range(ACROSS):
                x = m / (ACROSS - 1) * 2.0 - 1.0                      # -1 .. 1 across it
                a = th + half * x * (jag[0] if x < 0 else jag[1])
                # (rounded across, its edges curled, a fold or two down it)
                rr = r + 0.004 * (1.0 - x * x) + curl * x * x + 0.003 * np.sin(x * 4.0 + k * 14.0 + ph[3])
                P.append(c + (u * np.cos(a) + v * np.sin(a)) * rr)
                AL.append(k)
                AC.append(m / (ACROSS - 1))
                PAST.append(max(0.0, d - L))
        F = []
        for q in range(n):
            a0, b0 = q * ACROSS, (q + 1) * ACROSS
            for m in range(ACROSS - 1):
                F += [[a0 + m, b0 + m, b0 + m + 1], [a0 + m, b0 + m + 1, a0 + m + 1]]
        AL = np.array(AL)
        out.append((np.array(P), np.array(F), AL, np.array(AC), hang_of(AL, np.array(PAST)) * rng.uniform(0.8, 1.15)))
    return out


# ----------------------------------------------------------------- the hand ---

def hand_field(p):
    """The right hand's skin as a distance field, in its own frame: the wrist
    at the origin, the fingers up +y, the palm facing +z, the thumb at +x."""
    # the palm: a flat pad, narrower at the wrist, thin (a gaunt hand)
    q = p - np.array([0.0, 0.052, 0.0])
    half = np.array([0.036, 0.047, 0.0085])
    half_x = half[0] * (0.74 + 0.26 * np.clip((p[..., 1] + 0.005) / 0.1, 0.0, 1.0))
    dq = np.abs(q) - np.stack([half_x, np.full_like(half_x, half[1]), np.full_like(half_x, half[2])], -1)
    palm = np.linalg.norm(np.maximum(dq, 0.0), axis=-1) + np.minimum(dq.max(-1), 0.0) - 0.008
    # (hollowed a little: the palm's cup)
    palm = np.maximum(palm, -(np.linalg.norm(p - np.array([0.0, 0.055, 0.052]), axis=-1) - 0.047))
    d = palm
    # the wrist and the forearm going up into the sleeve: thin, two bones' worth
    d = smin(d, round_cone(p, [0.0, 0.012, 0.0], [0.0, -0.05, 0.0], 0.0215, 0.0195), 0.012)
    d = smin(d, round_cone(p, [0.0, -0.05, 0.0], [0.0, -0.2, 0.0], 0.0195, 0.027), 0.01)
    # the fingers: [where it leaves the palm (x), how long, how far it's
    # spread (degrees, + towards the thumb), how thick at its root]
    fingers = [(0.0275, 0.127, 9.0, 0.0086), (0.0095, 0.144, 2.0, 0.009), (-0.0095, 0.132, -5.0, 0.0085), (-0.0275, 0.104, -12.0, 0.0075)]
    curl = (13.0, 27.0, 22.0)     # each joint's bend towards the palm (degrees): a hand half closed, to take hold
    for x0, long, spread, r0 in fingers:
        a = np.array([x0, 0.096, 0.001])
        sp = np.radians(spread)
        way = np.array([np.sin(sp), np.cos(sp), 0.0])
        bend = 0.0
        one = None
        for j, part in enumerate((0.44, 0.31, 0.25)):
            bend += np.radians(curl[j])
            dirn = np.array([way[0] * np.cos(bend), way[1] * np.cos(bend), np.sin(bend)])
            b = a + dirn * long * part
            r1 = r0 * (1.0 - 0.14 * j)
            r2 = r0 * (1.0 - 0.14 * (j + 1))
            bone = round_cone(p, a, b, r1 * 0.9, r2 * 0.88)
            knuckle = np.linalg.norm(p - a, axis=-1) - r1 * 1.16     # (knobby joints)
            part_d = smin(bone, knuckle, 0.004)
            one = part_d if one is None else smin(one, part_d, 0.003)
            a = b
        d = smin(d, one, 0.007)
    # the thumb: off the side of the palm, forward of it, in two joints
    a = np.array([0.03, 0.024, 0.004])
    b = np.array([0.052, 0.052, 0.014])
    th = round_cone(p, a, b, 0.0125, 0.0105)
    c = b + norm([0.5, 0.78, 0.38]) * 0.052
    th = smin(th, smin(round_cone(p, b, c, 0.0098, 0.0086), np.linalg.norm(p - b, axis=-1) - 0.0118, 0.004), 0.003)
    e = c + norm([0.32, 0.8, 0.5]) * 0.043
    th = smin(th, smin(round_cone(p, c, e, 0.0084, 0.0064), np.linalg.norm(p - c, axis=-1) - 0.0099, 0.004), 0.003)
    d = smin(d, th, 0.008)
    return d


def hand(grid=0.0024):
    lo = np.array([-0.06, -0.205, -0.045])
    hi = np.array([0.115, 0.275, 0.095])
    n = np.ceil((hi - lo) / grid).astype(int) + 1
    ax = [lo[i] + np.arange(n[i]) * grid for i in range(3)]
    g = np.stack(np.meshgrid(*ax, indexing="ij"), -1)
    vol = hand_field(g.reshape(-1, 3)).reshape(n)
    v, f, nr, _ = measure.marching_cubes(vol, level=0.0, spacing=(grid, grid, grid))
    v = v + lo
    # (open at the top of the forearm, inside the sleeve: cut level there)
    keep = v[f].mean(1)[:, 1] > -0.19
    f = f[keep]
    used = np.unique(f)
    remap = -np.ones(len(v), int)
    remap[used] = np.arange(len(used))
    v, f = v[used], remap[f]
    # (thinned to HAND_TRIS triangles, keeping its shape: the polygoniser
    # makes far more than a dark hand needs)
    if len(f) > HAND_TRIS:
        import fast_simplification
        v, f = fast_simplification.simplify(v.astype(np.float32), f.astype(np.int32), target_count=HAND_TRIS)
        v = v.astype(float)
        f = f.astype(int)
    # (its skin facing out, whichever way the polygoniser turned it)
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    if ((v[f].mean(1) - v.mean(0)) * fn).sum() < 0:
        f = f[:, ::-1]
    return v, f


# --------------------------------------------------------------------- main ---

def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if len(args) < 2:
        raise SystemExit(__doc__)
    src, dst = args[0], args[1]
    j, b = load(src)
    pr = j["meshes"][0]["primitives"][0]
    at = pr["attributes"]
    P = acc(j, b, at["POSITION"]).astype(float)
    N = acc(j, b, at["NORMAL"]).astype(float)
    UV = acc(j, b, at["TEXCOORD_0"]).astype(float)
    J = acc(j, b, at["JOINTS_0"]).astype(int)
    Wt = acc(j, b, at["WEIGHTS_0"]).astype(float)
    wtype = j["accessors"][at["WEIGHTS_0"]]["componentType"]
    if wtype != 5126:
        Wt = Wt / (255.0 if wtype == 5121 else 65535.0)
    I = acc(j, b, pr["indices"]).reshape(-1, 3).astype(int)
    UV2 = acc(j, b, at["TEXCOORD_1"]).astype(float) if "TEXCOORD_1" in at else np.zeros((len(P), 2))
    names, rest = rest_places(j)
    bone = {nm: i for i, nm in enumerate(names)}

    # --- out with the old: this tool's own arms from an earlier run, or the
    # model's two bare ones
    gone = np.zeros(len(P), bool)
    if (UV2[:, 1] > 0.5).any():
        gone = UV2[:, 1] > 0.5
        print("taking out this tool's earlier arms: %d corners" % gone.sum())
    else:
        full = np.zeros((len(P), len(names)))
        for k in range(4):
            np.add.at(full, (np.arange(len(P)), J[:, k]), Wt[:, k])
        _, weld = np.unique(np.round(P, 5), axis=0, return_inverse=True)
        par = np.arange(weld.max() + 1)

        def find(x):
            while par[x] != x:
                par[x] = par[par[x]]
                x = par[x]
            return x
        for a, bb, c in weld[I]:
            ra, rb = find(a), find(bb)
            if ra != rb:
                par[rb] = ra
            ra, rc = find(a), find(c)
            if ra != rc:
                par[rc] = ra
        comp = np.array([find(x) for x in range(len(par))])[weld]
        for side in ("Right", "Left"):
            chain = [i for i, nm in enumerate(names) if nm in (side + "Arm", side + "ForeArm") or nm.startswith(side + "Hand")]
            share = full[:, chain].sum(1)
            found = 0
            for c in np.unique(comp):
                m = comp == c
                if m.sum() >= 300 and share[m].mean() > 0.95:
                    gone |= m
                    found += 1
                    print("%s arm: a bare piece of %d corners, from y %.2f to %.2f" % (side, m.sum(), P[m][:, 1].min(), P[m][:, 1].max()))
            if found != 1:
                raise SystemExit("%s arm: %d bare pieces found (1 expected): not touched" % (side, found))
    keep_tri = ~gone[I].any(1)
    I = I[keep_tri]
    keep = ~gone
    remap = -np.ones(len(P), int)
    remap[keep] = np.arange(keep.sum())
    P, N, UV, J, Wt, UV2 = P[keep], N[keep], UV[keep], J[keep], Wt[keep], UV2[keep]
    I = remap[I]
    UV2[:] = 0.0

    rng = np.random.default_rng(1130)
    hv, hf = hand()
    hn_local = vertex_normals(hv, hf)
    new = {"P": [], "N": [], "UV": [], "J": [], "W": [], "UV2": [], "I": []}
    base = len(P)
    for side, sgn in (("Right", 1.0), ("Left", -1.0)):
        S, E, W = rest[side + "Arm"], rest[side + "ForeArm"], rest[side + "Hand"]
        # --- its sleeve: a dark lining, and strips of the robe's cloth over it
        line = arm_line(S, E, W)
        L, elbow_s = line[2], line[3]
        ke = elbow_s / L
        n_sleeve = 0
        n_tris = 0
        deepest = 0.0
        parts = [("lining",) + lining(line, rng)]
        for st in strips(line, rng):
            parts.append(("strip", st[0], st[1], st[2], st[4], st[3]))
        for part in parts:
            sp, sf, al, hang = part[1], part[2], part[3], part[4]
            sn = vertex_normals(sp, sf)
            # (facing out from the arm's line)
            mid = np.array([at_line(line, min(k, 1.0) * L)[0] for k in al])
            if ((sp - mid) * sn).sum() < 0:
                sf = sf[:, ::-1]
                sn = -sn
            if part[0] == "lining":
                u = DARK[0] + (DARK[2] - DARK[0]) * (0.5 + 0.45 * np.sin(al * 40.0))
                v = np.full(len(sp), (DARK[1] + DARK[3]) * 0.5)
            else:
                # a strip: a stretch of one of the robe's panels, its long
                # side down the strip
                c = CLOTH[int(rng.integers(len(CLOTH)))]
                along = np.clip(al / max(al.max(), 1e-6), 0.0, 1.0)
                if rng.random() < 0.5:
                    along = 1.0 - along
                across = part[5] if rng.random() < 0.5 else 1.0 - part[5]
                if (c[2] - c[0]) >= (c[3] - c[1]):
                    u = c[0] + (c[2] - c[0]) * along
                    v = c[1] + (c[3] - c[1]) * across
                else:
                    u = c[0] + (c[2] - c[0]) * across
                    v = c[1] + (c[3] - c[1]) * along
            # the bones: the upper arm, the forearm, eased round the elbow
            w_fore = smooth(ke - 0.07, ke + 0.07, np.clip(al, 0, 1))
            jj = np.zeros((len(sp), 4), int)
            ww = np.zeros((len(sp), 4))
            jj[:, 0] = bone[side + "Arm"]
            jj[:, 1] = bone[side + "ForeArm"]
            ww[:, 0] = 1.0 - w_fore
            ww[:, 1] = w_fore
            off = base + sum(len(x) for x in new["P"])
            new["P"].append(sp)
            new["N"].append(sn)
            new["UV"].append(np.stack([u, v], 1))
            new["J"].append(jj)
            new["W"].append(ww)
            new["UV2"].append(np.stack([hang, np.ones(len(sp))], 1))
            new["I"].append(sf + off)
            n_sleeve += len(sp)
            n_tris += len(sf)
            deepest = max(deepest, float(hang.max()))
        # --- its hand: the wrist at the hand's bone, the fingers on down the
        # forearm's line, the palm to the body, the thumb forward
        Y = norm(W - E)
        Z = norm(np.array([sgn, 0.0, 0.0]) - Y * (Y @ np.array([sgn, 0.0, 0.0])))
        X = np.cross(Y, Z) if sgn > 0 else np.cross(Z, Y)
        R = np.stack([X, Y, Z], 1)
        hp = (hv * HAND_SIZE) @ R.T + W
        hn = hn_local @ R.T
        # (the left hand is the right one in a mirror: its corners' order turned)
        ff = hf if sgn > 0 else hf[:, ::-1]
        w_hand = smooth(-0.035, 0.012, hv[:, 1])
        jj = np.zeros((len(hp), 4), int)
        ww = np.zeros((len(hp), 4))
        jj[:, 0] = bone[side + "Hand"]
        jj[:, 1] = bone[side + "ForeArm"]
        ww[:, 0] = w_hand
        ww[:, 1] = 1.0 - w_hand
        hu = DARK[0] + (DARK[2] - DARK[0]) * (0.5 + 0.4 * np.sin(hv[:, 0] * 90.0))
        hvv = DARK[1] + (DARK[3] - DARK[1]) * np.clip((hv[:, 1] + 0.2) / 0.45, 0.0, 1.0)
        off = base + sum(len(x) for x in new["P"])
        new["P"].append(hp)
        new["N"].append(hn)
        new["UV"].append(np.stack([hu, hvv], 1))
        new["J"].append(jj)
        new["W"].append(ww)
        new["UV2"].append(np.stack([np.zeros(len(hp)), np.ones(len(hp))], 1))
        new["I"].append(ff + off)
        print("%s arm: a sleeve of %d corners (%.2f m, a lining and %d strips, hanging up to %.2f m), a hand of %d corners, %d triangles in all"
              % (side, n_sleeve, L, STRIPS, deepest, len(hp), n_tris + len(ff)))
    if "--report" in sys.argv:
        return
    P = np.concatenate([P] + new["P"])
    N = np.concatenate([N] + new["N"])
    UV = np.concatenate([UV] + new["UV"])
    J = np.concatenate([J] + new["J"])
    Wt = np.concatenate([Wt] + new["W"])
    UV2 = np.concatenate([UV2] + new["UV2"])
    I = np.concatenate([I] + new["I"])
    Wt = Wt / np.maximum(Wt.sum(1, keepdims=True), 1e-9)
    N = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
    at["POSITION"] = add(j, b, P, "VEC3", 5126, 34962, True)
    at["NORMAL"] = add(j, b, N, "VEC3", 5126, 34962)
    at["TEXCOORD_0"] = add(j, b, UV, "VEC2", 5126, 34962)
    at["TEXCOORD_1"] = add(j, b, UV2, "VEC2", 5126, 34962)
    at["JOINTS_0"] = add(j, b, J, "VEC4", 5123, 34962)
    at["WEIGHTS_0"] = add(j, b, Wt, "VEC4", 5126, 34962)
    at.pop("TANGENT", None)
    pr["indices"] = add(j, b, I.reshape(-1, 1), "SCALAR", 5125, 34963)
    save(dst, j, b)
    print("%s: %d corners, %d triangles" % (dst, len(P), len(I)))


if __name__ == "__main__":
    main()

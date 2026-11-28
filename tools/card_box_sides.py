#!/usr/bin/env python3
"""Paints over the two round marks on the sides of Bram's card box (28 November,
Gary's yes): Tripo painted the bases of the scroll roller's handle knobs there,
and tools/card_box_lid.py took the knobs themselves off. Each mark is covered
with the box's own wood from further along the same side panel (the panel's
pixels are found by where they sit on the model, so the grain is the panel's),
feathered into what's round it.

    python3 tools/card_box_sides.py [assets/models/ashford/card_box]
"""
import json, struct, sys
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

stem = sys.argv[1] if len(sys.argv) > 1 else "assets/models/ashford/card_box"
# where the knobs stood (their middles on the model, from Gary's file) and how far over to take wood from
KNOBS = [(-1, 0.245, 0.033), (1, 0.257, 0.014)]   # (side, y, z)
R_IN, R_OUT, SHIFT = 0.05, 0.072, 0.13

b = open(stem + ".glb", "rb").read()
cl, = struct.unpack("<I", b[12:16]); j = json.loads(b[20:20 + cl])
off = 20 + cl; bl, = struct.unpack("<I", b[off:off + 4]); binc = b[off + 8:off + 8 + bl]
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}; DT = {5126: np.float32, 5125: np.uint32}
def acc(i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; o = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    return np.frombuffer(binc, DT[a["componentType"]], a["count"] * NC[a["type"]], o).reshape(a["count"], NC[a["type"]])
pr = j["meshes"][0]["primitives"][0]   # the body
P = acc(pr["attributes"]["POSITION"]).astype(float); UV = acc(pr["attributes"]["TEXCOORD_0"]).astype(float)
I = acc(pr["indices"]).reshape(-1, 3).astype(int)
atlas = np.asarray(Image.open(stem + "_atlas.png").convert("RGB")).astype(np.float64)
S = atlas.shape[0]
fn = np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]); fn /= np.linalg.norm(fn, axis=1, keepdims=True) + 1e-12
C = P[I].mean(1)
out = atlas.copy()
done = np.zeros(atlas.shape[:2], bool)
for sx, cy, cz in KNOBS:
    sel = np.where((fn[:, 0] * sx > 0.8) & (C[:, 0] * sx > 0.28) & (C[:, 1] > 0.08) & (C[:, 1] < 0.34) & (C[:, 2] > -0.19) & (C[:, 2] < 0.34))[0]
    pix, pos = [], []
    for t in sel:
        uv = UV[I[t]] * S; p3 = P[I[t]]
        x0, y0 = np.floor(uv.min(0)).astype(int); x1, y1 = np.ceil(uv.max(0)).astype(int)
        xs, ys = np.meshgrid(np.arange(max(0, x0), min(S, x1 + 1)), np.arange(max(0, y0), min(S, y1 + 1)))
        q = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
        a, bb, c = uv
        m = np.array([[bb[0] - a[0], c[0] - a[0]], [bb[1] - a[1], c[1] - a[1]]])
        if abs(np.linalg.det(m)) < 1e-9:
            continue
        l = np.linalg.solve(m, (q - a).T).T
        w = np.stack([1 - l[:, 0] - l[:, 1], l[:, 0], l[:, 1]], 1)
        inside = (w >= -1e-6).all(1)
        pix.append(q[inside].astype(int)); pos.append(w[inside] @ p3)
    pix = np.concatenate(pix); pos = np.concatenate(pos)
    # wood is taken only from wood (the panel's faces share the picture with
    # its brass rim and corners at their edges)
    col = atlas[pix[:, 1], pix[:, 0]] / 255.0
    mx, mn = col.max(1), col.min(1)
    hue = np.degrees(np.arctan2(np.sqrt(3) * (col[:, 1] - col[:, 2]), 2 * col[:, 0] - col[:, 1] - col[:, 2])) % 360
    wood = (hue < 32) & ((mx - mn) / (mx + 1e-6) > 0.45) & (mx > 0.22) & (mx < 0.75)
    far = np.hypot(pos[:, 1] - cy, pos[:, 2] - cz) > R_OUT + 0.01
    pool = np.where(wood & far)[0]
    tree = cKDTree(pos[pool, 1:])
    d = np.hypot(pos[:, 1] - cy, pos[:, 2] - cz)
    near = d < R_OUT
    dz = SHIFT if cz + SHIFT < 0.3 else -SHIFT
    _, src = tree.query(np.stack([pos[near, 1], pos[near, 2] + dz], 1))
    src = pool[src]
    k = np.clip((R_OUT - d[near]) / (R_OUT - R_IN), 0, 1)[:, None]
    tx, ty = pix[near, 0], pix[near, 1]
    sxp, syp = pix[src, 0], pix[src, 1]
    out[ty, tx] = out[ty, tx] * (1 - k) + atlas[syp, sxp] * k
    done[ty, tx] = True
    print("side %+d: %d of the panel's pixels covered, wood taken from %+.2f along it" % (sx, int((k > 0.5).sum()), dz))
# (where a seam of the picture runs through a mark, the texels just outside
# the faces, which the game blends in when it draws the edge, still held the
# mark and showed as a dotted line: they take the nearest covered colour)
import cv2
from scipy.ndimage import distance_transform_edt
faces = np.zeros(atlas.shape[:2], np.uint8)
for mesh in j["meshes"]:
    for prim in mesh["primitives"]:
        uvs = acc(prim["attributes"]["TEXCOORD_0"]).astype(float) * S
        tri = acc(prim["indices"]).reshape(-1, 3).astype(int)
        cv2.fillPoly(faces, [np.round(uvs[t] - 0.5).astype(np.int32) for t in tri], 1)
dist, (iy, ix) = distance_transform_edt(~done, return_indices=True)
gutter = (faces == 0) & (dist <= 4)
out[gutter] = out[iy[gutter], ix[gutter]]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(stem + "_atlas.png")

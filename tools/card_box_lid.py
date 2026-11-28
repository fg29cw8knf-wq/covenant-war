#!/usr/bin/env python3
"""Gary's Tripo card box (28 November: Brams_card_box.glb, made open, one mesh)
-> the game's card_box.glb, laid out as his first box was: the body, and the
lid on a node of its own ("Hinged_Lid", its origin on the hinge along the back
rim) shut at rest, so AshfordP1/Ashford.open_box_lid opens it by turning it
-105 degrees about X (he made it open 92.6, leaning back 2.6). The lid is the
pieces wholly above the rim behind the middle; the two ends of the scroll
roller that stood out of the box's sides as handles (0.15 of its width each
side, where the hands take the box by its sides) are left off. Its colour
picture goes beside it as card_box_atlas.png (2048), its normal and roughness
maps from tools/derive_maps.py, the brass made metal by tools/card_box_maps.py.

    python3 tools/card_box_lid.py <Gary's .glb> assets/models/ashford/card_box.glb assets/models/ashford/card_box_atlas.png
"""
import json, struct, sys, io, math
import numpy as np
from PIL import Image
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
src, out_glb, out_png = sys.argv[1], sys.argv[2], sys.argv[3]
b = open(src, "rb").read()
cl, = struct.unpack("<I", b[12:16]); j = json.loads(b[20:20+cl])
off = 20 + cl; bl, = struct.unpack("<I", b[off:off+4]); binc = b[off+8:off+8+bl]
NC = {"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}
DT = {5126:np.float32,5123:np.uint16,5125:np.uint32,5121:np.uint8}
def acc(i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]
    o = v.get("byteOffset",0)+a.get("byteOffset",0)
    return np.frombuffer(binc, DT[a["componentType"]], a["count"]*NC[a["type"]], o).reshape(a["count"], NC[a["type"]]).copy()
pr = j["meshes"][0]["primitives"][0]
P = acc(pr["attributes"]["POSITION"]).astype(np.float64)
N = acc(pr["attributes"]["NORMAL"]).astype(np.float64) if "NORMAL" in pr["attributes"] else None
UV = acc(pr["attributes"]["TEXCOORD_0"]).astype(np.float64)
I = acc(pr["indices"]).reshape(-1,3).astype(np.int64)
img = j["images"][j["textures"][j["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["source"]]
bv = j["bufferViews"][img["bufferView"]]
tex = Image.open(io.BytesIO(binc[bv.get("byteOffset",0):bv.get("byteOffset",0)+bv["byteLength"]])).convert("RGB")
print("texture", tex.size, "normals", N is not None)
# pieces
_, inv = np.unique(np.round(P,5), axis=0, return_inverse=True); inv = inv.ravel()
T = inv[I]; n = inv.max()+1
g = coo_matrix((np.ones(3*len(T)), (T.ravel(), np.roll(T,1,axis=1).ravel())), shape=(n,n))
nc, lab = connected_components(g, directed=False)
tl = lab[T[:,0]]
rods, lidc = [], []
for c in range(nc):
    V = P[I[tl==c]].reshape(-1,3)
    if np.abs(V[:,0]).max() > 0.45:
        rods.append(c)
    elif V[:,1].min() > 0.33 and V.mean(0)[2] < -0.15:
        lidc.append(c)
keep = ~np.isin(tl, rods)
lid_t = np.isin(tl, lidc) & keep
body_t = keep & ~lid_t
print("rod pieces", rods, "lid pieces", len(lidc), "tris body/lid", body_t.sum(), lid_t.sum())
LV = np.unique(I[lid_t]); BV = np.unique(I[body_t])
L = P[LV]
# the lid's slope: its long axis in the y-z plane (not the crescent on top)
core = L[L[:,1] < 0.84]
c0 = core[:, 1:].mean(0)
u, s, vt = np.linalg.svd(core[:, 1:] - c0)
d = vt[0] * (1 if vt[0][0] > 0 else -1)          # (dy, dz) up the lid
tilt = math.degrees(math.atan2(-d[1], d[0]))      # leaning back from upright
open_deg = 90 + tilt
# the hinge: where the lid's foot meets the body's back rim
foot = L[L[:,1] < L[:,1].min() + 0.03]
Bp = P[BV]
back = Bp[Bp[:,2] < -0.12]
hinge = np.array([0.0, foot[:,1].min(), foot[:,2].mean()])
print("lid tilt back %.1f deg -> opened %.1f deg; hinge y %.3f z %.3f; body back rim y %.3f" % (tilt, open_deg, hinge[1], hinge[2], back[:,1].max()))
def rx(deg):
    a = math.radians(deg); c, s_ = math.cos(a), math.sin(a)
    return np.array([[1,0,0],[0,c,-s_],[0,s_,c]])
R = rx(open_deg)   # open -> closed (the game opens by -105 about X)
Lc = (P[LV] - hinge) @ R.T
# the shut lid's frame meets the body's rim where Gary made them meet (seen in
# cross-sections: its edges come down on the walls' tops at y 0.33); what lies
# lower is the jewel on its underside and the scroll roller inside, hidden shut
pts = Lc + hinge
lift = 0.002
print("closed lid lifted %.3f clear of the body" % lift)
hinge_node = hinge + np.array([0, lift, 0])
print("closed lid spans z %.3f..%.3f (body front %.3f), top y %.3f" % (pts[:,2].min(), pts[:,2].max(), Bp[:,2].max(), pts[:,1].max()+lift))
def remap(tri_mask, verts, newpos, rot=None):
    m = {v:i for i,v in enumerate(verts)}
    idx = np.vectorize(m.get)(I[tri_mask]).astype(np.uint32)
    nrm = None if N is None else (N[verts] @ rot.T if rot is not None else N[verts])
    return newpos.astype(np.float32), (None if nrm is None else nrm.astype(np.float32)), UV[verts].astype(np.float32), idx
meshes = [remap(body_t, BV, P[BV]), remap(lid_t, LV, Lc, R)]
# write
blob = bytearray(); views = []; accs = []
def add(arr, target, typ, ct, mm=False):
    global blob
    while len(blob) % 4: blob += b"\0"
    o = len(blob); blob += arr.tobytes()
    views.append({"buffer":0,"byteOffset":o,"byteLength":arr.nbytes, **({"target":target} if target else {})})
    a = {"bufferView":len(views)-1,"componentType":ct,"count":len(arr) if arr.ndim>1 else arr.size,"type":typ}
    if mm: a["min"] = arr.min(0).tolist(); a["max"] = arr.max(0).tolist()
    accs.append(a); return len(accs)-1
gm = []
for pos, nrm, uv, idx in meshes:
    attrs = {"POSITION": add(pos, 34962, "VEC3", 5126, True), "TEXCOORD_0": add(uv, 34962, "VEC2", 5126)}
    if nrm is not None:
        nrm /= np.linalg.norm(nrm, axis=1, keepdims=True) + 1e-12
        attrs["NORMAL"] = add(nrm.astype(np.float32), 34962, "VEC3", 5126)
    ia = add(idx.ravel(), 34963, "SCALAR", 5125)
    gm.append({"primitives":[{"attributes":attrs,"indices":ia,"material":0}]})
gm[0]["name"] = "Box_Body"; gm[1]["name"] = "Hinged_Lid"
doc = {"asset":{"version":"2.0","generator":"Gary's Tripo card box, lid on its hinge (tools/card_box_lid.py)"},
 "scene":0,"scenes":[{"nodes":[0]}],
 "nodes":[{"name":"Brams_Card_Box","children":[1,2]},{"name":"Box_Body","mesh":0},
          {"name":"Hinged_Lid","mesh":1,"translation":hinge_node.tolist()}],
 "meshes":gm,
 "materials":[{"name":"Card_Box","pbrMetallicRoughness":{"baseColorTexture":{"index":0},"metallicFactor":0.0,"roughnessFactor":0.78}}],
 "textures":[{"source":0,"sampler":0}],"samplers":[{"magFilter":9729,"minFilter":9987}],
 "images":[{"name":"atlas","uri":out_png.split("/")[-1]}],
 "buffers":[{"byteLength":len(blob)}],"bufferViews":views,"accessors":accs}
js = json.dumps(doc, separators=(",",":")).encode()
js += b" " * (-len(js) % 4); blob += b"\0" * (-len(blob) % 4)
with open(out_glb, "wb") as f:
    f.write(struct.pack("<III", 0x46546C67, 2, 12+8+len(js)+8+len(blob)))
    f.write(struct.pack("<II", len(js), 0x4E4F534A)); f.write(js)
    f.write(struct.pack("<II", len(blob), 0x004E4942)); f.write(blob)
t2 = tex if tex.width <= 2048 else tex.resize((2048,2048), Image.LANCZOS)
t2.save(out_png)
print("written", out_glb, len(js)+len(blob), "bytes;", out_png, t2.size)

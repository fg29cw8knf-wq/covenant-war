#!/usr/bin/env python3
"""Repacks a .glb keeping only the data something points at (28 November: the
Blazehound and Veilfox came out of glb_rename_clips.py, glb_weld.py and
split_creature.py at 13.8 and 10.5 MB, two thirds of it the dropped clips' and the
unwelded arrays left as dead weight; 4.8 and 3.4 MB after this). Nothing on screen
changes. Run it last, on the file in assets/.

    python3 tools/glb_compact.py in.glb out.glb [--dry]
"""
import json, struct, sys
src, dst = sys.argv[1], sys.argv[2]
b = open(src, "rb").read()
cl, = struct.unpack("<I", b[12:16]); j = json.loads(b[20:20+cl])
off = 20+cl; bl, = struct.unpack("<I", b[off:off+4]); binc = b[off+8:off+8+bl]
# (a file whose data is reached any other way is left as it is: sparse
# accessors, compressed meshes)
def _views_elsewhere(o, top=True):
    if isinstance(o, dict):
        return any((k == "bufferView" and not top) or _views_elsewhere(v, False) for k, v in o.items()
                   if not (top and k in ("accessors", "images", "bufferViews", "buffers")))
    if isinstance(o, list):
        return any(_views_elsewhere(v, False) for v in o)
    return False
if any("sparse" in a for a in j.get("accessors", [])) or _views_elsewhere(j) or len(j.get("buffers", [])) != 1:
    print("%s: left as it is (its data is reached other than by accessors and pictures)" % src)
    sys.exit(0)
dry = "--dry" in sys.argv
used = set(a["bufferView"] for a in j.get("accessors", []) if "bufferView" in a)
used |= set(im["bufferView"] for im in j.get("images", []) if "bufferView" in im)
# accessors nothing points at go too
refs = set()
def walk(o):
    if isinstance(o, dict):
        for k, v in o.items():
            if k in ("POSITION","NORMAL","TANGENT","TEXCOORD_0","TEXCOORD_1","JOINTS_0","WEIGHTS_0","COLOR_0","indices","input","output","inverseBindMatrices") and isinstance(v, int):
                refs.add(v)
            walk(v)
    elif isinstance(o, list):
        for v in o: walk(v)
walk({k: j[k] for k in ("meshes","animations","skins") if k in j})
amap = {}; accs = []
for i, a in enumerate(j["accessors"]):
    if i in refs:
        amap[i] = len(accs); accs.append(a)
def remap(o):
    if isinstance(o, dict):
        return {k: (amap[v] if k in ("POSITION","NORMAL","TANGENT","TEXCOORD_0","TEXCOORD_1","JOINTS_0","WEIGHTS_0","COLOR_0","indices","input","output","inverseBindMatrices") and isinstance(v, int) else remap(v)) for k, v in o.items()}
    if isinstance(o, list): return [remap(v) for v in o]
    return o
for k in ("meshes","animations","skins"):
    if k in j: j[k] = remap(j[k])
j["accessors"] = accs
used = set(a["bufferView"] for a in accs if "bufferView" in a) | set(im["bufferView"] for im in j.get("images", []) if "bufferView" in im)
vmap = {}; views = []; blob = bytearray()
for i, v in enumerate(j["bufferViews"]):
    if i not in used: continue
    while len(blob) % 4: blob += b"\0"
    o = v.get("byteOffset", 0); data = binc[o:o+v["byteLength"]]
    nv = dict(v); nv["byteOffset"] = len(blob); blob += data
    vmap[i] = len(views); views.append(nv)
for a in accs:
    if "bufferView" in a: a["bufferView"] = vmap[a["bufferView"]]
for im in j.get("images", []):
    if "bufferView" in im: im["bufferView"] = vmap[im["bufferView"]]
j["bufferViews"] = views; j["buffers"] = [{"byteLength": len(blob)}]
js = json.dumps(j, separators=(",",":")).encode(); js += b" " * (-len(js) % 4); blob += b"\0" * (-len(blob) % 4)
if dry:
    print("%s: %d KB -> %d KB" % (src, len(b) // 1024, (28 + len(js) + len(blob)) // 1024))
    sys.exit(0)
with open(dst, "wb") as f:
    f.write(struct.pack("<III", 0x46546C67, 2, 12+8+len(js)+8+len(blob)))
    f.write(struct.pack("<II", len(js), 0x4E4F534A)); f.write(js)
    f.write(struct.pack("<II", len(blob), 0x004E4942)); f.write(blob)
print("%s: %d KB -> %d KB (%d of %d accessors, %d of %d views kept)" % (dst, len(b)//1024, (28+len(js)+len(blob))//1024, len(accs), len(amap) and len(refs) or 0, len(views), len(vmap)))

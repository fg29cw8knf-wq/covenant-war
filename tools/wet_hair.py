#!/usr/bin/env python3
"""Wet hair and a drop's path for the hero's face (3 December, night, Gary's
"2 yes 3 yes": a drop of sweat running down his face as he sits holding his
neck, and the front of his hair wet and stuck to his forehead).

Reads tests/face_probe.tscn's CSV (each vertex near his head in the mouth's
frame, with its colour) and writes scripts/world/wet_hair.gd:

- for each hair vertex in front of his forehead and temples, how far to press
  it down onto the skin behind it (along that skin's normal, to WET_GAP off
  it, WET_FLAT of the way), and the skin's normal to turn it to; and for all
  the front hair, how wet it is (darker, shinier) -- by vertex number, read in
  the shader by VERTEX_ID (jaw.gdshaderinc, character_nm.gdshader);
- the path a drop runs down the side of his face, each side: points on the
  skin from under the hair at the temple to the jaw, and the skin's normal.

  VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a godot --rendering-driver vulkan \
      --rendering-method forward_plus --path . res://tests/face_probe.tscn -- /tmp/face.csv
  python3 tools/wet_hair.py /tmp/face.csv 60287
"""
import base64
import csv
import struct
import sys

import numpy as np
from scipy.spatial import cKDTree

WET_GAP = 0.004      # (off the skin when pressed down, the mouth frame's m)
WET_FLAT = 0.85      # (how much of the way down)
K = 12               # (skin points the surface under a hair point is read from)
# (just in front of the ear, down from under the temple's hair to the jaw: well
# back from the eye, where it would read as a tear)
DRIP_YZ = [(0.098, -0.082), (0.072, -0.084), (0.046, -0.085), (0.02, -0.084),
           (-0.006, -0.082), (-0.032, -0.078), (-0.056, -0.07)]


def lin(c):
    c = float(c)
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else "/tmp/face.csv"
    n_verts = int(sys.argv[2]) if len(sys.argv) > 2 else 60287
    rows = list(csv.DictReader(open(src)))
    vi = np.array([int(r["vi"]) for r in rows])
    P = np.array([[float(r["hx"]), float(r["hy"]), float(r["hz"])] for r in rows])
    N = np.array([[float(r["nx"]), float(r["ny"]), float(r["nz"])] for r in rows])
    hw = np.array([float(r["head_w"]) for r in rows])
    rgb = np.array([[lin(r["r"]), lin(r["g"]), lin(r["b"])] for r in rows])
    lum = rgb @ np.array([0.3, 0.59, 0.11])
    chroma = (rgb[:, 0] - rgb[:, 2]) / np.maximum(rgb[:, 0], 1e-4)
    on_head = hw > 0.9
    skin = (hw > 0.5) & (lum > 0.12) & (P[:, 1] > -0.09)
    hair = on_head & (lum < 0.08) & (chroma > 0.6)
    sk = cKDTree(P[skin])
    SP, SN = P[skin], N[skin]
    out = []
    pressed = 0
    for i in np.nonzero(hair)[0]:
        p = P[i]
        x, y, z = p
        # (the front hair: above the brows to the crown's front, the temples)
        wet = smooth(-0.09, -0.04, z) * (1.0 - smooth(0.2, 0.25, y)) * smooth(0.06, 0.085, y) * (1.0 - smooth(0.11, 0.135, abs(x)))
        if wet <= 0.01:
            continue
        d, j = sk.query(p, k=K)
        s = SP[j].mean(0)
        n = SN[j].mean(0)
        n /= max(np.linalg.norm(n), 1e-6)
        hgt = float(np.dot(p - s, n))
        # (pressed down: the fringe and over the temples, below the hairline's
        # top, where there's skin near enough under it to press onto)
        w = smooth(0.2, 0.17, y) * smooth(-0.07, -0.04, z) * (1.0 - smooth(0.1, 0.125, abs(x))) * (1.0 - smooth(0.05, 0.08, d.mean()))
        disp = np.zeros(3)
        blend = 0.0
        if hgt > WET_GAP and w > 0.01:
            disp = -n * (hgt - WET_GAP) * WET_FLAT * w
            blend = 0.45 * w
            pressed += 1
        out.append((int(vi[i]), disp, wet, n, blend))
    print("wet_hair: %d hair points wet, %d pressed down; most pressed %.1f mm" % (
        len(out), pressed, max(np.linalg.norm(o[1]) for o in out) * 1000))
    blob = bytearray()
    for v, disp, wet, n, blend in out:
        q = [int(round(c * 10000)) for c in disp] + [int(round(wet * 10000))] + [int(round(c * 10000)) for c in n] + [int(round(blend * 10000))]
        blob += struct.pack("<i8h", v, *[max(-32767, min(32767, c)) for c in q])
    # the drop's path, each side: points on the skin there
    drips = {}
    for side in (1, -1):
        sel = (lum > 0.12) & (hw > 0.15) & (P[:, 1] > -0.09) & (P[:, 0] * side > 0.025)
        tree = cKDTree(P[sel][:, 1:])
        pts, nrm = [], []
        for (y, z) in DRIP_YZ:
            idx = tree.query_ball_point([y, z], 0.008)
            if not idx:
                idx = [tree.query([y, z])[1]]
            cand = P[sel][idx]
            cn = N[sel][idx]
            order = np.argsort(-cand[:, 0] * side)[:4]
            pts.append(cand[order].mean(0))
            nn = cn[order].mean(0)
            nrm.append(nn / np.linalg.norm(nn))
        drips[side] = (pts, nrm)
        print("wet_hair: drip side %d:" % side, " ".join("(%.3f %.3f %.3f)" % tuple(p) for p in pts))
    b64 = base64.b64encode(bytes(blob)).decode()
    lines = ["extends RefCounted",
             "## Made by tools/wet_hair.py from tests/face_probe.tscn: don't edit by hand.",
             "## The hero's wet hair (each front hair vertex: how far it's pressed down onto",
             "## the skin, how wet, the skin's normal, by vertex number) and the path a drop",
             "## of sweat runs down each side of his face (3 December, night, Gary's \"2 yes",
             "## 3 yes\"). The mouth's frame, the shader's (jaw.gdshaderinc).",
             "",
             "const MODEL := \"player_a\"",
             "const VERTS := %d" % n_verts,
             "const ROW := 1024   # (texels a row: two a vertex)",
             "const COUNT := %d" % len(out),
             "const DATA := \"%s\"" % b64,
             ""]
    for side, name in ((1, "DRIP_PLUS"), (-1, "DRIP_MINUS")):
        pts, nrm = drips[side]
        lines.append("const %s := [%s]" % (name, ", ".join("Vector3(%.4f, %.4f, %.4f)" % tuple(p) for p in pts)))
        lines.append("const %s_N := [%s]" % (name, ", ".join("Vector3(%.3f, %.3f, %.3f)" % tuple(p) for p in nrm)))
    lines += ["",
              "static var _tex: ImageTexture",
              "",
              "",
              "## The texture the shader reads (wet_hair_tex): two texels a vertex, its",
              "## pressing down and wetness, then the skin's normal and how far it turns.",
              "static func texture() -> ImageTexture:",
              "\tif _tex != null:",
              "\t\treturn _tex",
              "\tvar rows := int(ceil(float(VERTS * 2) / float(ROW)))",
              "\tvar img := Image.create_empty(ROW, rows, false, Image.FORMAT_RGBAH)",
              "\timg.fill(Color(0, 0, 0, 0))",
              "\tvar raw := Marshalls.base64_to_raw(DATA)",
              "\tfor k in COUNT:",
              "\t\tvar o := k * 20",
              "\t\tvar v := raw.decode_s32(o)",
              "\t\tvar q := []",
              "\t\tfor j in 8:",
              "\t\t\tq.append(raw.decode_s16(o + 4 + j * 2) / 10000.0)",
              "\t\tvar t := v * 2",
              "\t\timg.set_pixel(t % ROW, t / ROW, Color(q[0], q[1], q[2], q[3]))",
              "\t\timg.set_pixel((t + 1) % ROW, (t + 1) / ROW, Color(q[4], q[5], q[6], q[7]))",
              "\t_tex = ImageTexture.create_from_image(img)",
              "\treturn _tex",
              ""]
    open("scripts/world/wet_hair.gd", "w").write("\n".join(lines))
    print("wet_hair: wrote scripts/world/wet_hair.gd (%d bytes of data)" % len(b64))


if __name__ == "__main__":
    main()

"""Mends a bad patch of a face's paint from the same place on its other side.

(29 December, the talks filmed close: Corin seemed to wink all through his
letter. His maker's picture has a scrambled strip over his right eye, half a
green smear and no eye in it, and a hard-edged pink wedge down the left of his
nose. Each has a clean twin across his face.)

  1. the face's paint laid flat from the front, in the model's own metres
     (tools/heal_face.py's), the locks of hair hanging over it left out: they're
     what stands well ahead of the same place on the other side;
  2. each patch (a polygon, in metres from the Head bone, seen from the front)
     filled from the picture turned over about the face's own middle line, the
     tones joined at its edges (Poisson);
  3. written back texel by texel, more softly at the patch's edge and on what's
     side-on to the front, and the gutters filled again (tools/atlas_paint.py).

    git show 322d701:assets/models/characters/corin_atlas.png > /tmp/corin_atlas_was.png
    python3 tools/mirror_face.py corin /tmp/corin_atlas_was.png [--debug /tmp/face.png]

Writes assets/models/characters/<name>_atlas.png.
"""
import argparse, os, sys
import cv2
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from atlas_paint import Body, at_texels, covered, regutter, texels  # noqa: E402
from heal_face import S, bilinear, front  # noqa: E402

CHARS = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets/models/characters")

# name: the window (m from the Head bone: x0, x1, y0, y1), the face's middle line's
# x, how much higher his right side's drawn than his left (m), the patches: [the
# polygon to mend, how soft its edge is (m)]
FACES = {
    "corin": dict(win=(-0.085, 0.075, 0.020, 0.135), mid=-0.0020, up=0.0017, patches=[
        # his right eye, lids and all, from under the brow to the bag
        [[(-0.0680, 0.0915), (-0.0655, 0.1015), (-0.0600, 0.1035), (-0.0480, 0.1020), (-0.0350, 0.1000), (-0.0200, 0.0985), (-0.0165, 0.0890),
          (-0.0200, 0.0800), (-0.0290, 0.0755), (-0.0420, 0.0752), (-0.0560, 0.0790), (-0.0640, 0.0850)], 0.0022],
        # the left of his nose, and under that nostril
        [[(0.0040, 0.0955), (0.0090, 0.0950), (0.0150, 0.0800), (0.0205, 0.0600), (0.0225, 0.0425), (0.0170, 0.0400),
          (0.0045, 0.0590)], 0.0012],
        [[(0.0010, 0.0500), (0.0160, 0.0510), (0.0190, 0.0445), (0.0110, 0.0400), (-0.0020, 0.0325), (0.0000, 0.0420)], 0.0012],
    ]),
    # Corin's mam (and the elder, the same face): the dark slivers by her left eye,
    # down that side of her nose and over the cheek
    "corin_mam": dict(win=(-0.080, 0.075, 0.010, 0.130), mid=-0.0035, up=0.0, patches=[
        [[(0.0035, 0.1015), (0.0150, 0.0990), (0.0360, 0.0985), (0.0455, 0.1000), (0.0480, 0.0920), (0.0440, 0.0800),
          (0.0405, 0.0600), (0.0350, 0.0420), (0.0190, 0.0405), (0.0135, 0.0500), (0.0120, 0.0560), (0.0060, 0.0700),
          (0.0015, 0.0860)], 0.0020],
    ]),
}
FACES["elder"] = FACES["corin_mam"]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("name")
    ap.add_argument("atlas")
    ap.add_argument("--debug")
    o = ap.parse_args()
    spec = FACES[o.name]
    body = Body(os.path.join(CHARS, o.name + ".glb"))
    head = body.joint_at["Head"]
    A = np.asarray(Image.open(o.atlas).convert("RGB")).astype(np.float64)
    H, W = A.shape[:2]
    x0, x1, y0, y1 = spec["win"]
    win = (head[0] + x0, head[0] + x1, head[1] + y0, head[1] + y1)

    def turned(a):
        """A picture of the window turned over about the face's middle."""
        h, w = a.shape[:2]
        c = (spec["mid"] - x0) * S
        dy = spec["up"] * S
        # (the picture's right is his left: what's at x comes from 2c - x, and his
        # right side's `up` higher than his left)
        gx, gy = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32))
        side = np.where(gx < c, dy, -dy).astype(np.float32)
        return cv2.remap(a.astype(np.float32), (2 * c - gx).astype(np.float32), gy + side, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)

    # the hair off it: twice, as one lock can hang over another
    keep = np.ones(len(body.idx), bool)
    mids = body.pos[body.idx].mean(1)
    for _ in range(4):
        ids = np.where(keep)[0]
        zb, uvb, tb = front(body.pos, body.idx[ids], body.uv, win)
        z = np.where(np.isfinite(zb), zb, -1.0)
        least = np.minimum(z, turned(z))
        least = cv2.blur(least, (15, 15))
        i = ((mids[:, 0] - win[0]) * S).astype(int)
        j = ((win[3] - mids[:, 1]) * S).astype(int)
        inside = (i >= 0) & (i < z.shape[1]) & (j >= 0) & (j < z.shape[0])
        hair = np.zeros(len(keep), bool)
        hair[inside] = mids[inside, 2] > least[j[inside], i[inside]] + 0.0065
        # (a face's own nose and lips stand ahead of nothing: they're in the middle)
        hair &= np.abs(mids[:, 0] - head[0] - spec["mid"]) > 0.012
        if not (hair & keep).any():
            break
        keep &= ~hair
    ids = np.where(keep)[0]
    zb, uvb, tb = front(body.pos, body.idx[ids], body.uv, win)
    P = bilinear(A, uvb[..., 0] * W, uvb[..., 1] * H)
    P[~np.isfinite(zb)] = 128.0
    was = P.copy()
    soft = np.zeros(P.shape[:2])
    for poly, edge in spec["patches"]:
        pts = np.array([[(x - x0) * S, (y1 - y) * S] for x, y in poly])
        m = np.zeros(P.shape[:2], np.uint8)
        cv2.fillPoly(m, [pts.round().astype(np.int32)], 255)
        src = turned(P).clip(0, 255).round().astype(np.uint8)
        ys, xs = np.where(m > 0)
        at = (int((xs.min() + xs.max()) // 2), int((ys.min() + ys.max()) // 2))
        got = cv2.seamlessClone(src, P.clip(0, 255).round().astype(np.uint8), m.copy(), at, cv2.NORMAL_CLONE).astype(np.float64)
        d = cv2.distanceTransform(m, cv2.DIST_L2, 5) / S
        k = np.clip(d / edge, 0, 1)
        k = k * k * (3 - 2 * k)
        P = P * (1 - k[..., None]) + got * k[..., None]
        soft = np.maximum(soft, k)
    if o.debug:
        Image.fromarray(np.concatenate([was, P], 1).clip(0, 255).astype(np.uint8)).save(o.debug)
    # back onto the texels: whatever's on the face there and seen from the front
    tri = body.pos[body.idx]
    near = keep & (tri[:, :, 0].max(1) > win[0]) & (tri[:, :, 0].min(1) < win[1]) & (tri[:, :, 1].max(1) > win[2]) & (tri[:, :, 1].min(1) < win[3])
    n = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0])
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    near &= np.abs(n[:, 2]) > 0.06   # (either way round: some of his nose is inside out)
    pix, t, bary = texels(body, np.where(near)[0], W, H)
    at = at_texels(body, body.pos, t, bary)
    px = (at[:, 0] - win[0]) * S
    py = (win[3] - at[:, 1]) * S
    ok = (px > 1) & (px < P.shape[1] - 2) & (py > 1) & (py < P.shape[0] - 2)
    pix, t, at, px, py = pix[ok], t[ok], at[ok], px[ok], py[ok]
    seen = at[:, 2] > zb[py.astype(int), px.astype(int)] - 0.006
    k = bilinear(soft[..., None], px, py)[:, 0] * seen
    new = bilinear(P, px, py)
    flat = A.reshape(-1, 3)
    on = k > 0.003
    flat[pix[on]] = flat[pix[on]] * (1 - k[on, None]) + new[on] * k[on, None]
    changed = np.zeros(W * H, bool)
    changed[pix[on]] = True
    print("mirror_face: %d texels mended, %d triangles of hair left out" % (int(on.sum()), int((~keep).sum())))
    A = flat.reshape(H, W, 3)
    img = A.clip(0, 255)
    regutter(img, covered(body, W, H), changed.reshape(H, W))
    Image.fromarray(img.round().astype(np.uint8)).save(os.path.join(CHARS, o.name + "_atlas.png"))


if __name__ == "__main__":
    main()

"""Pale cloth that Tripo made shiny, made cloth again (1 January: Tam's canvas apron shone like
a wet tile, and the others' shirts and shawls a little): wherever a model's paint is pale and has
next to no colour in it, its roughness is brought up to --rough and, with --all, any metal in it
taken off (left out, what's more than half metal is taken for metal and let be).

  python3 tools/cloth_matte.py WHO [--rough 0.72] [--all] [--keep x,y,w,h ...]

--keep: patches of the picture to leave alone (the eyes' own). In place, on
assets/models/characters/WHO_mr.png."""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
Image.MAX_IMAGE_PIXELS = None
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "models", "characters")


def main(a):
    who, rough, every = a[0], float(a[a.index("--rough") + 1]) if "--rough" in a else 0.72, "--all" in a
    C = np.asarray(Image.open(os.path.join(D, who + "_atlas.png")).convert("RGB")).astype(np.int16)
    f = os.path.join(D, who + "_mr.png")
    M = np.asarray(Image.open(f).convert("RGB")).copy()
    assert M.shape == C.shape, "the two pictures differ in size"
    lo, hi = C.min(2), C.max(2)
    m = (lo > 105) & ((hi - lo) < 0.34 * hi)
    if not every:
        m &= M[..., 2] < 128
    m = nd.binary_closing(m, iterations=2)
    for i, s in enumerate(a):
        if s == "--keep":
            x, y, w, h = [int(v) for v in a[i + 1].split(",")]
            m[y:y + h, x:x + w] = False
    k = np.clip(nd.gaussian_filter(m.astype(np.float32), 2.0) * 1.3, 0, 1) * (m | nd.binary_dilation(m, iterations=3))
    for i, s in enumerate(a):
        if s == "--keep":
            x, y, w, h = [int(v) for v in a[i + 1].split(",")]
            k[y:y + h, x:x + w] = 0
    g = M[..., 1].astype(np.float32)
    was = float(np.median(g[m])) / 255 if m.any() else 0
    M[..., 1] = np.round(g + np.maximum(rough * 255 - g, 0) * k)
    M[..., 2] = np.round(M[..., 2] * (1 - k))
    Image.fromarray(M).save(f)
    print("%s: pale cloth %.1f%% of the picture, roughness %.2f in the middle, now at least %.2f" % (who, 100 * m.mean(), was, rough))


if __name__ == "__main__":
    main(sys.argv[1:])

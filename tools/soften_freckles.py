#!/usr/bin/env python3
"""Player A's freckles taken right down (1 January 2027).

Gary, 1 January: "Players face now has brown marks over it". They were his
freckles (tools/paint_face_marks.py, 26 November, from his sheet's "light
freckles over his nose"): painted when every talk was seen from across the
green. Filmed close (TalkCam, 29 December) they read as spots: his face has few
texels, so each freckle is two or three of them, dark.

This takes them back to a trace: every texel the freckle painting darkened is
brought KEEP of the way back to what was under it (the picture before that
commit), and nothing else is touched: the scar through his eyebrow (lighter
than what was under it) stays, and so does everything painted since.

    python3 tools/soften_freckles.py BEFORE.png [ATLAS.png] [--keep 0.18]

BEFORE.png: the atlas as it was before the freckles
(git show cde9874:assets/models/characters/player_a_atlas.png).
"""
import sys
import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    keep = 0.18
    if "--keep" in sys.argv:
        keep = float(sys.argv[sys.argv.index("--keep") + 1])
    before_path = args[0]
    atlas_path = args[1] if len(args) > 1 else "assets/models/characters/player_a_atlas.png"
    src = Image.open(atlas_path)
    mode = src.mode
    cur = np.asarray(src.convert("RGBA")).astype(np.float32)
    was = np.asarray(Image.open(before_path).convert("RGBA")).astype(np.float32)
    assert cur.shape == was.shape, "the two pictures aren't the same size"
    lum = np.array([0.3, 0.59, 0.11], np.float32)
    darker = (cur[..., :3] @ lum) < (was[..., :3] @ lum) - 0.5
    out = cur.copy()
    out[darker, :3] = was[darker, :3] + (cur[darker, :3] - was[darker, :3]) * keep
    n = int(darker.sum())
    Image.fromarray(np.clip(np.rint(out), 0, 255).astype(np.uint8), "RGBA").convert(mode).save(atlas_path, optimize=False)
    print("soften_freckles: %d texels brought %.0f%% of the way back (%s)" % (n, (1.0 - keep) * 100.0, atlas_path))


if __name__ == "__main__":
    main()

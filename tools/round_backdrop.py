"""The country round an arena, made to go right round it (1 January 2027: the
strip was a flat wall behind the rival, so a shot to the side saw it stop, and
one from the rival's side looked out on nothing). Each strip's last eighth is
faded into its first, so its ends meet; DuelField3D wraps it on a round wall
(BACK_TURN is where its middle falls).

  python3 tools/round_backdrop.py      writes assets/art/mats/round_<arena>.jpg from back_<arena>.jpg
"""
import glob, os, re
import numpy as np
from PIL import Image

M = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets/art/mats/")
LAP = 0.12
for f in sorted(glob.glob(M + "back_*.jpg")):
    n = os.path.basename(f)[5:-4]
    a = np.asarray(Image.open(f).convert("RGB")).astype(np.float32); w = a.shape[1]; k = int(w * LAP) // 4 * 4; p = w - k
    out = a[:, :p].copy(); t = np.linspace(0, 1, k)[None, :, None]; t = t * t * (3 - 2 * t)
    out[:, :k] = (1 - t) * a[:, p:p + k] + t * a[:, :k]
    Image.fromarray(out.clip(0, 255).astype("u1")).save(M + "round_%s.jpg" % n, quality=93, subsampling=0)
    g = open(f + ".import").read()
    g = re.sub(r'path(\.\w+)?=.*\n', '', g); g = re.sub(r'metadata=\{.*?\}\n', '', g, flags=re.S); g = re.sub(r'dest_files=.*\n', '', g); g = re.sub(r'uid=.*\n', '', g)
    if not os.path.exists(M + "round_%s.jpg.import" % n):
        open(M + "round_%s.jpg.import" % n, "w").write(g.replace("back_%s" % n, "round_%s" % n))
    print(n, out.shape, "middle at %.4f" % (w / 2 / p))

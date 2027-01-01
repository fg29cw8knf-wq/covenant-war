#!/usr/bin/env python3
"""His open collar's wings and his shirt's front edges, found on his model
(tools/collar_cloth.py and tools/make_collar.py both need them).

A flap's top is a shirt-coloured triangle round his neck and chest with
something under it within UNDER_MOST (it lies on him, it isn't him); its
underside faces what's under it, with the top just behind; its walls are every
triangle all of whose corners are a flap's. `beneath` is what they lie on: what
shows once they're gone.

    find(name) -> {"flap", "top", "under", "beneath": one bool a triangle, and
                   what was worked out on the way: "g", "atlas", "tc", "cen", "n",
                   "area", "theta", "reg", "shirt", "axis"}
"""
import os
import sys
from collections import defaultdict

import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
CHARS = os.path.join(ROOT, "assets", "models", "characters")

UNDER_MOST = 0.05         # a flap has something under it within this (m)
UNDER_LEAST = 0.0012      # ... and not its own other side
FLAP_ROUND = 122.0        # nothing further round from his front than this (degrees): his collar stands at the back
REGION_Y = (1.30, 1.58)
REGION_R = 0.21
FLAP_SIZE = 2048          # the flap picture's side (his atlas is twice it)
LEAN = 0.7                # how far to either side of square-on he's looked at (radians)
BEHIND_MOST = 0.12        # what's behind a flap is him if it's within this (m)
# (Tried on 1 January and not kept: all of his open shirt taken away, which leaves
# holes the shape of his collar's wings, as there's nothing of him under them where
# they're joined on; and only what has something behind it however he's looked at,
# which leaves half of each wing, cut off ragged.)
ALL_GO = True
# And the last try, kept: nothing is taken away at all. Every texel of his open
# shirt, the front edges too, turns to his waistcoat's cloth, so his waistcoat has
# lapels down to its top button and the closed shirt sits inside them. No holes,
# no cut edges, nothing of him under them needed. (With only the wings turned and
# the front edges taken away, the join between the two was ragged and the dark of
# his inside showed along it.)
ALL_TURN = True
JOINED_STEPS = 5          # how far from a flap, triangle to triangle, the rest of the shirt still turns with it
_found = {}


def colours(atlas, uv):
    h, w = atlas.shape[:2]
    x = np.clip((uv[:, 0] % 1.0) * w, 0, w - 1).astype(int)
    y = np.clip((uv[:, 1] % 1.0) * h, 0, h - 1).astype(int)
    return atlas[y, x]


def turn_frac_all(turn, py, px, pt, nt):
    """How much of each triangle's texels turn (0..1)."""
    part = np.zeros(nt)
    cnt = np.zeros(nt)
    np.add.at(cnt, pt, 1.0)
    np.add.at(part, pt, turn[py, px].astype(float))
    return np.where(cnt > 0, part / np.maximum(cnt, 1), 0.0)


def find(name):
    if name in _found:
        return _found[name]
    import make_collar as mc
    g = mc.read_glb(os.path.join(CHARS, name + ".glb"))
    tune = mc.TUNE[name]
    P, T, UV = g["pos"], g["idx"], g["uv"]
    atlas_im = Image.open(os.path.join(CHARS, name + "_atlas.png")).convert("RGB")
    atlas = np.asarray(atlas_im).astype(np.float32) / 255.0
    AW, AH = atlas_im.size
    axis = np.array([tune["axis"][0], 0.0, tune["axis"][1]])
    C = P[T]
    cen = C.mean(1)
    nn = np.cross(C[:, 1] - C[:, 0], C[:, 2] - C[:, 0])
    area = np.linalg.norm(nn, axis=1) / 2.0
    n = nn / (np.linalg.norm(nn, axis=1, keepdims=True) + 1e-12)
    tc = (colours(atlas, UV[T][:, 0]) + colours(atlas, UV[T][:, 1]) + colours(atlas, UV[T][:, 2]) + colours(atlas, UV[T].mean(1))) / 4.0
    lum = tc @ np.array([0.3, 0.59, 0.11])
    sat = (tc.max(1) - tc.min(1)) / np.maximum(tc.max(1), 1e-3)
    shirt = (lum > 0.5) & (sat < 0.42)
    rad = cen - axis
    rad[:, 1] = 0.0
    r = np.hypot(rad[:, 0], rad[:, 2])
    theta = np.degrees(np.arctan2(rad[:, 0], rad[:, 2]))
    reg = (cen[:, 1] > REGION_Y[0]) & (cen[:, 1] < REGION_Y[1]) & (r < REGION_R)
    R = np.nonzero(reg)[0]
    V0 = C[R, 0]
    E1 = C[R, 1] - C[R, 0]
    E2 = C[R, 2] - C[R, 0]
    in_r = {int(t): i for i, t in enumerate(R)}

    def ray(o, d, skip, tmax):
        h = np.cross(d, E2)
        a = (E1 * h).sum(1)
        ok = np.abs(a) > 1e-12
        f = np.where(ok, 1.0 / np.where(ok, a, 1.0), 0.0)
        s = o - V0
        u = f * (s * h).sum(1)
        q = np.cross(s, E1)
        v = f * (q @ d)
        t = f * (E2 * q).sum(1)
        hit = ok & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6) & (t > 1e-5) & (t < tmax)
        if skip is not None:
            hit[skip] = False
        if not hit.any():
            return None
        k = int(np.argmin(np.where(hit, t, 1e9)))
        return float(t[k]), int(R[k])

    # ---- the tops of the flaps: shirt, with something under it
    top = np.zeros(len(T), bool)
    for ti in np.nonzero(shirt & reg & (np.abs(theta) <= FLAP_ROUND))[0]:
        hit = ray(cen[ti] - n[ti] * 0.0004, -n[ti], in_r[int(ti)], UNDER_MOST)
        if hit is not None and hit[0] > UNDER_LEAST:
            top[ti] = True
    # (the one big piece of them: a stray triangle on his chin or a sleeve isn't his collar)
    key = np.round(P * 50000).astype(np.int64)
    _, weld = np.unique(key, axis=0, return_inverse=True)
    weld = weld.reshape(-1)
    Tw = weld[T]
    edge = defaultdict(list)
    sel = np.nonzero(top)[0]
    for ti in sel:
        a, b, c = Tw[ti]
        for e in ((a, b), (b, c), (c, a)):
            edge[tuple(sorted((int(e[0]), int(e[1]))))].append(int(ti))
    par = {int(t): int(t) for t in sel}

    def find(a):
        while par[a] != a:
            par[a] = par[par[a]]
            a = par[a]
        return a

    for ts in edge.values():
        for t in ts[1:]:
            ra, rb = find(ts[0]), find(t)
            if ra != rb:
                par[rb] = ra
    comp = defaultdict(list)
    for t in sel:
        comp[find(int(t))].append(int(t))
    main = max(comp.values(), key=lambda ts: area[ts].sum())
    top[:] = False
    top[main] = True
    # ---- their undersides: facing what's under them (near), with the top just behind
    under = np.zeros(len(T), bool)
    for ti in np.nonzero(reg & ~top & (np.abs(theta) <= FLAP_ROUND + 6.0))[0]:
        back = ray(cen[ti] - n[ti] * 0.0004, -n[ti], in_r[int(ti)], 0.014)
        if back is None or not top[back[1]]:
            continue
        under[ti] = True
    # ---- and the walls between: every triangle all of whose corners are a flap's
    fv = np.zeros(weld.max() + 1, bool)
    fv[np.unique(Tw[top | under])] = True
    flap = fv[Tw].all(1) & reg & (np.abs(theta) <= FLAP_ROUND + 6.0)
    flap |= top | under
    # ---- what of them can go. A flap lying on his waistcoat or his chest can: what
    # it lay on is there to be seen instead. But where a wing is joined on, by his
    # neck, the shirt IS his surface: taken away it left a hole you could see the
    # room through. So it's settled a texel at a time (a triangle at a time the cut
    # came out in shreds): a texel of a top goes only if there's something of him
    # under it whichever way it's looked at (straight down through it, and leaning
    # four ways), so the line where the shirt stops is where his waistcoat starts.
    all_flap = flap.copy()
    keep = ~all_flap[R]
    KV0, KE1, KE2, KR = V0[keep], E1[keep], E2[keep], R[keep]
    size = FLAP_SIZE
    tri_of = np.full((size, size), -1, np.int32)
    px_l, py_l, pt_l, pp_l = [], [], [], []
    for ti in np.nonzero(top)[0]:
        uvt = (UV[T[ti]] % 1.0) * size
        x0, x1 = int(np.floor(uvt[:, 0].min())), int(np.ceil(uvt[:, 0].max()))
        y0, y1 = int(np.floor(uvt[:, 1].min())), int(np.ceil(uvt[:, 1].max()))
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        qx, qy = xs.ravel() + 0.5, ys.ravel() + 0.5
        d = (uvt[1, 1] - uvt[2, 1]) * (uvt[0, 0] - uvt[2, 0]) + (uvt[2, 0] - uvt[1, 0]) * (uvt[0, 1] - uvt[2, 1])
        if abs(d) < 1e-9:
            continue
        w0 = ((uvt[1, 1] - uvt[2, 1]) * (qx - uvt[2, 0]) + (uvt[2, 0] - uvt[1, 0]) * (qy - uvt[2, 1])) / d
        w1 = ((uvt[2, 1] - uvt[0, 1]) * (qx - uvt[2, 0]) + (uvt[0, 0] - uvt[2, 0]) * (qy - uvt[2, 1])) / d
        w2 = 1.0 - w0 - w1
        # (a texel's in if its middle is, or near enough that the triangle's edge crosses it)
        inside = (w0 >= -0.02) & (w1 >= -0.02) & (w2 >= -0.02)
        if not inside.any():
            continue
        w = np.clip(np.stack([w0[inside], w1[inside], w2[inside]], 1), 0.0, 1.0)
        w /= w.sum(1, keepdims=True)
        px_l.append(xs.ravel()[inside])
        py_l.append(ys.ravel()[inside])
        pt_l.append(np.full(int(inside.sum()), ti))
        pp_l.append(w @ C[ti])
    px = np.clip(np.concatenate(px_l), 0, size - 1)
    py = np.clip(np.concatenate(py_l), 0, size - 1)
    pt = np.concatenate(pt_l)
    pp = np.concatenate(pp_l)
    nt = n[pt]
    KN = n[KR]
    # the ways he's looked at: square on to that side of him, from a stride to
    # either side of that, and from above; and straight down through the flap, for
    # what it lies on. Something of him has to be the first thing behind the texel,
    # and facing the looker (the far inside of his own back doesn't count: it isn't drawn)
    out_r = pp - axis
    out_r[:, 1] = 0.0
    out_r /= np.maximum(np.linalg.norm(out_r, axis=1, keepdims=True), 1e-9)
    side = np.cross(np.array([0.0, 1.0, 0.0]), out_r)
    looks = [-nt,
             -out_r,
             -(out_r * np.cos(LEAN) + side * np.sin(LEAN)),
             -(out_r * np.cos(LEAN) - side * np.sin(LEAN)),
             -(out_r * np.cos(0.45) + np.array([0.0, 1.0, 0.0]) * np.sin(0.45))]
    covered = np.ones(len(pp), bool)
    first = np.full(len(pp), -1, np.int64)
    for li, dirs in enumerate(looks if not ALL_GO else looks[:1]):
        dirs = dirs / np.linalg.norm(dirs, axis=1, keepdims=True)
        for c0 in range(0, len(pp), 192):
            dd = dirs[c0:c0 + 192]
            o = pp[c0:c0 + 192] + dd * 0.0004
            h = np.cross(dd[:, None, :], KE2[None, :, :])
            a = (KE1[None] * h).sum(2)
            okr = np.abs(a) > 1e-12
            f = np.where(okr, 1.0 / np.where(okr, a, 1.0), 0.0)
            sv = o[:, None, :] - KV0[None]
            u = f * (sv * h).sum(2)
            q = np.cross(sv, KE1[None])
            v = f * (q * dd[:, None, :]).sum(2)
            t = f * (KE2[None] * q).sum(2)
            hit = okr & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6) & (t > 1e-5) & (t < BEHIND_MOST)
            anyhit = hit.any(1)
            k = np.argmin(np.where(hit, t, 1e9), axis=1)
            facing = (KN[k] * dd).sum(1) < -0.02
            if li == 0:
                first[c0:c0 + 192] = np.where(anyhit & facing, KR[k], -1)
            else:
                covered[c0:c0 + 192] &= anyhit & facing
    gone = np.zeros((size, size), bool)
    is_top = np.zeros((size, size), bool)
    is_top[py, px] = True
    gone[py, px] = covered
    tri_of[py, px] = pt
    if ALL_GO:
        gone = is_top.copy()
    # ---- and which way each goes. What lies on his skin or on more shirt (the
    # shirt's front edges, the inside of each wing) is taken away: the closed shirt
    # is there instead. What lies on his waistcoat, or on nothing (most of each
    # wing: where it's joined on it IS his shoulder), can't be: it'd leave a hole
    # the shape of a collar. It's TURNED, drawn as his waistcoat's own cloth, so the
    # wing that was his shirt's collar is his waistcoat's lapel.
    mxc = tc.max(1)
    lightish = (mxc > 0.4)
    under_light = np.zeros(len(pp), bool)
    has = first >= 0
    under_light[has] = lightish[first[has]]
    turn = np.zeros((size, size), bool)
    turn[py, px] = ~under_light
    # (no specks either way)
    for _ in range(2):
        pad_g = np.pad(turn.astype(np.int16), 4)
        pad_t = np.pad(is_top.astype(np.int16), 4)
        sg = np.zeros((size, size), np.int16)
        st = np.zeros((size, size), np.int16)
        for dy in range(9):
            for dx in range(9):
                sg += pad_g[dy:dy + size, dx:dx + size]
                st += pad_t[dy:dy + size, dx:dx + size]
        turn = is_top & (sg * 2 >= st)
    gone = is_top & ~turn
    if ALL_TURN:
        turn = is_top.copy()
        gone = np.zeros((size, size), bool)
    # (no specks: a texel goes as most of the tops' texels round it do)
    for _ in range(2):
        pad_g = np.pad(gone.astype(np.int16), 3)
        pad_t = np.pad(is_top.astype(np.int16), 3)
        sg = np.zeros((size, size), np.int16)
        st = np.zeros((size, size), np.int16)
        for dy in range(7):
            for dx in range(7):
                sg += pad_g[dy:dy + size, dx:dx + size]
                st += pad_t[dy:dy + size, dx:dx + size]
        gone = is_top & (sg * 2 > st)
    # ---- a triangle at a time, for those who need it so: all of it gone, or part
    part = np.zeros(len(T))
    cnt = np.zeros(len(T))
    np.add.at(cnt, pt, 1.0)
    np.add.at(part, pt, gone[py, px].astype(float))
    frac = np.where(cnt > 0, part / np.maximum(cnt, 1), 0.0)
    # an underside or a wall goes with the top nearest it
    tops_i = np.nonzero(top)[0]
    rest_gone = np.zeros(len(T), bool)
    for ti in np.nonzero(all_flap & ~top)[0]:
        near = tops_i[int(np.argmin(np.linalg.norm(cen[tops_i] - cen[ti], axis=1)))]
        rest_gone[ti] = frac[near] > 0.7
    turn_part = np.zeros(len(T))
    np.add.at(turn_part, pt, turn[py, px].astype(float))
    turn_frac = np.where(cnt > 0, turn_part / np.maximum(cnt, 1), 0.0)
    rest_turn = np.zeros(len(T), bool)
    for ti in np.nonzero(all_flap & ~top)[0]:
        near = tops_i[int(np.argmin(np.linalg.norm(cen[tops_i] - cen[ti], axis=1)))]
        rest_turn[ti] = turn_frac[near] >= 0.3
    rest_gone &= ~rest_turn
    if ALL_TURN:
        rest_turn = all_flap & ~top
        rest_gone = np.zeros(len(T), bool)
        # ... and whatever else of his shirt is left showing between the closed
        # shirt and his waistcoat turns with them: the strip of shirt under each
        # front edge, and the few triangles of it that are painted the colour of
        # skin (the inside of its folds: against his chest nobody saw them, on a
        # lapel they were pink flecks). Everything joined to a flap, corner to
        # corner, that isn't his waistcoat already and isn't his bare neck and chest.
        mx_ = tc.max(1)
        mn_ = tc.min(1)
        sat_ = (mx_ - mn_) / np.maximum(mx_, 1e-6)
        dl = np.maximum(mx_ - mn_, 1e-6)
        hue = np.where(mx_ == tc[:, 0], ((tc[:, 1] - tc[:, 2]) / dl) % 6, np.where(mx_ == tc[:, 1], (tc[:, 2] - tc[:, 0]) / dl + 2, (tc[:, 0] - tc[:, 1]) / dl + 4)) * 60
        skinny = (sat_ >= 0.36) & (hue >= 10) & (hue <= 27) & (mx_ > 0.5)
        top_line = mc.top_at(tune, theta)
        window = reg & (np.abs(theta) <= FLAP_ROUND) & (cen[:, 1] < top_line - 0.004) & (cen[:, 1] > tune["floor"])
        by_corner = defaultdict(list)
        for ti in np.nonzero(window)[0]:
            for v in Tw[ti]:
                by_corner[int(v)].append(int(ti))
        # his bare skin: skin-coloured, joined to the hollow of his throat
        cand = window & skinny & ~all_flap
        seed = int(np.argmin(np.linalg.norm(cen - np.array(tune["seed"]), axis=1) + np.where(cand, 0.0, 9.0)))
        bare = np.zeros(len(T), bool)
        bare[seed] = True
        todo = [seed]
        while todo:
            t0 = todo.pop()
            for v in Tw[t0]:
                for o in by_corner[int(v)]:
                    if cand[o] and not bare[o]:
                        bare[o] = True
                        todo.append(o)
        free = window & ~all_flap & ~bare & (mx_ > 0.4)
        more = np.zeros(len(T), bool)
        front = list(np.nonzero(all_flap)[0])
        for _ in range(JOINED_STEPS):
            nxt = []
            for t0 in front:
                for v in Tw[t0]:
                    for o in by_corner[int(v)]:
                        if free[o] and not more[o]:
                            more[o] = True
                            nxt.append(o)
            front = nxt
        rest_turn |= more
        print("collar_flaps: and %d more triangles of shirt joined to them turn too" % int(more.sum()))
    flap_full = (top & (frac > 0.995)) | rest_gone
    beneath = np.zeros(len(T), bool)
    sel = gone[py, px] & (first >= 0) & under_light
    beneath[np.unique(first[sel])] = True
    beneath &= ~all_flap
    kept = top & (frac < 0.5)
    print("collar_flaps: %s: of his open shirt (%d tops, %.0f cm2) %.0f%% of its texels go and %.0f%% turn to waistcoat; %d triangles go whole; what goes lay on %d of him" % (
        name, int(top.sum()), area[top].sum() * 1e4, 100.0 * gone.sum() / max(1, is_top.sum()), 100.0 * turn.sum() / max(1, is_top.sum()), int(flap_full.sum()), int(beneath.sum())))
    out = {"tex_px": px, "tex_py": py, "tex_pos": pp, "flap": flap_full, "all": all_flap, "turn": turn, "rest_turn": rest_turn, "turned": (top & (turn_frac_all(turn, py, px, pt, len(T)) > 0.5)) | rest_turn, "top": top, "under": under, "beneath": beneath, "kept": kept, "gone": gone, "tri_of": tri_of,
           "rest_gone": rest_gone, "size": size,
           "g": g, "atlas": atlas, "atlas_im": atlas_im, "tc": tc, "cen": cen, "n": n, "area": area, "theta": theta, "reg": reg, "shirt": shirt,
           "axis": axis, "tune": tune}
    _found[name] = out
    return out


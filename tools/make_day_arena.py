#!/usr/bin/env python3
"""The duel's green by day (29 December 2026), cut from Kit's daytime painting the
way the night's floor and sky were cut from Gary's (README, "The Ashford arena
repainted"): the same picture from the same place, so the same cut fits it. How
the night's floor lies in its painting is found by matching the one to the other.

  python3 tools/make_day_arena.py <the day painting>

writes assets/art/arenas/arena_ashford_day.jpg, assets/art/mats/mat_ashford_day.jpg,
back_ashford_day.jpg and ground_ashford_day_patch.png. The floor fades at its edge to
FROST, which the ground beyond it is drawn in (DuelField3D.DAY_GROUND: keep them the
same). Its normal and roughness maps are the night's: the stones are where they were.
"""
import os
import sys

import cv2
import numpy as np

A = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "art")
FROST = (0.60, 0.66, 0.60)      # RGB, as sRGB


def main(path):
    night = cv2.imread(A + "/arenas/arena_ashford.jpg")
    mat = cv2.imread(A + "/mats/mat_ashford.jpg")
    back = cv2.imread(A + "/mats/back_ashford.jpg")
    day = cv2.imread(path)
    h, w = night.shape[:2]
    if day.shape[:2] != (h, w):
        day = cv2.resize(day, (w, h), interpolation=cv2.INTER_AREA)
    grey = lambda i: cv2.createCLAHE(3, (8, 8)).apply(cv2.cvtColor(i, cv2.COLOR_BGR2GRAY))
    s = cv2.SIFT_create(12000)
    k1, d1 = s.detectAndCompute(grey(mat), None)
    k2, d2 = s.detectAndCompute(grey(night), None)
    m = [a for a, b in cv2.BFMatcher().knnMatch(d1, d2, k=2) if a.distance < 0.75 * b.distance]
    H, ok = cv2.findHomography(np.float32([k1[a.queryIdx].pt for a in m]), np.float32([k2[a.trainIdx].pt for a in m]), cv2.RANSAC, 2.0)
    n = mat.shape[0]
    cut = lambda im, border=cv2.BORDER_REPLICATE: cv2.warpPerspective(im, H, (n, n), flags=cv2.INTER_AREA | cv2.WARP_INVERSE_MAP, borderMode=border)
    print("%d matches, %d agree; the night's floor cut again: %.1f grey levels out in the middle" % (
        len(m), int(ok.sum()), np.abs(cut(night).astype(float) - mat)[n // 4:3 * n // 4, n // 4:3 * n // 4].mean()))
    # how much of the painting's left at each place (1 in the Circle, 0 past its edge): the
    # distance in from the edge of what the night's floor keeps, smooth all round
    keep = (cv2.GaussianBlur((mat.astype(np.float32).sum(2) + 6) / (cut(night).astype(np.float32).sum(2) + 6), (0, 0), 14) > 0.62)
    keep &= cv2.warpPerspective(np.full((h, w), 255, np.uint8), H, (n, n), flags=cv2.WARP_INVERSE_MAP) > 0
    num, lab, stats, _ = cv2.connectedComponentsWithStats(keep.astype(np.uint8))
    keep = lab == 1 + int(np.argmax(stats[1:, 4]))
    keep = cv2.morphologyEx(keep.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (161, 161)))
    inn = cv2.distanceTransform(keep, cv2.DIST_L2, 5)
    a = np.clip(inn / (n * 0.055), 0, 1)
    a = cv2.GaussianBlur(a * a * (3 - 2 * a), (0, 0), 9)[..., None]
    frost = np.array(FROST[::-1], np.float32) * 255
    floor = cut(day).astype(np.float32)
    # past the painting, more of its own lawn (a piece from the middle of the Circle, laid
    # edge to edge as mirrors of itself, its light evened out), going to plain frost at the
    # floor's own edge
    q = n // 2
    t = floor[q - 330:q + 330, q - 330:q + 330]
    t = t - cv2.GaussianBlur(t, (0, 0), 60) + frost
    t = np.vstack([np.hstack([t, t[:, ::-1]]), np.hstack([t[::-1], t[::-1, ::-1]])])
    r = n // t.shape[0] + 2
    lawn = np.tile(t, (r, r, 1))[300:300 + n, 170:170 + n]
    yy, xx = np.mgrid[0:n, 0:n]
    rim = np.clip((np.maximum(abs(xx - n / 2), abs(yy - n / 2)) / (n / 2) - 0.62) / 0.36, 0, 1)
    rim = (rim * rim * (3 - 2 * rim))[..., None]
    out = floor * a + (lawn * (1 - rim) + frost * rim) * (1 - a)
    cv2.imwrite(A + "/mats/mat_ashford_day.jpg", np.clip(out, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 92])
    # the sky behind: the top of the painting, its last rows going to the frost
    bh, bw = back.shape[:2]
    sky = cv2.resize(day[:int(round(h * 0.149))], (bw, bh), interpolation=cv2.INTER_AREA).astype(np.float32)
    k = np.clip((np.arange(bh) / bh - 0.7) / 0.3, 0, 1)
    k = (k * k * (3 - 2 * k))[:, None, None]
    cv2.imwrite(A + "/mats/back_ashford_day.jpg", np.clip(sky * (1 - k) + frost * k, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 92])
    # under a piece past the edge: a round of the lawn
    patch = cv2.imread(A + "/mats/ground_ashford_patch.png", cv2.IMREAD_UNCHANGED)
    p = patch.shape[0]
    q = n // 2 - p // 2
    under = np.clip(out[q:q + p, q:q + p], 0, 255).astype(np.uint8)
    cv2.imwrite(A + "/mats/ground_ashford_day_patch.png", np.dstack([under, patch[..., 3]]))
    cv2.imwrite(A + "/arenas/arena_ashford_day.jpg", day, [cv2.IMWRITE_JPEG_QUALITY, 88])


main(sys.argv[1])

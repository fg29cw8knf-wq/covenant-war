#!/usr/bin/env python3
"""Cloth under his fingers, for the hero doing his collar up (27 December;
Gary's yes to "a soft cloth sound as he does the buttons, because it's silent
at the moment").

Writes to assets/sfx, four takes each (Sfx picks one at random and moves its
pitch a little):
    cloth_pull      the shirt's two edges taken and drawn together
    cloth_button    a button worked through its hole: a short rub, the tug, a
                    very small tick of horn on linen
    cloth_smooth    a hand down the collar, once
Built from nothing, as the river's footsteps are (tools/make_steps.py):
friction is noise in short uneven catches, quicker and brighter as the hand
moves faster. A recording saved under the same name is used instead: the
RPG Audio pack Gary downloaded for the doors has cloth in it (cloth1 to
cloth4), if he ever wants the real thing.

    python3 tools/make_cloth.py [--out <folder>]

Needs numpy and scipy.
"""
import os
import sys
import wave

import numpy as np
from scipy import signal

SR = 44100
LOUD_WIN = 0.08
LEVEL = {"cloth_pull": 0.060, "cloth_button": 0.055, "cloth_smooth": 0.045}   # the loudest twelfth of a second (a step on wood is 0.094)
TAKES = 4


def band(x, lo, hi, order=2):
    return signal.sosfilt(signal.butter(order, [lo, hi], "band", fs=SR, output="sos"), x)


def rub(r, secs, speed, lo, hi, catches=70.0):
    """Cloth on cloth for `secs`: `speed` (0..1 at each of its points) is how
    fast the hand goes, which is how loud and how bright it is."""
    n = int(secs * SR)
    t = np.linspace(0.0, 1.0, n)
    v = np.interp(t, np.linspace(0, 1, len(speed)), speed)
    v = signal.sosfiltfilt(signal.butter(2, 18.0, fs=SR, output="sos"), v).clip(0.0, 1.0)
    white = r.standard_normal(n)
    soft = band(white, lo, hi * 0.5)
    bright = band(white, hi * 0.35, hi)
    # the weave catching: quick uneven swells, never a steady hiss
    c = band(r.standard_normal(n), catches * 0.35, catches * 1.6, 1)
    c = np.abs(c) / (np.abs(c).mean() + 1e-9)
    c = 0.45 + 0.55 * np.minimum(c, 2.6) / 1.4
    return (soft * v + bright * 0.55 * v ** 1.8) * c


def at(out, x, secs):
    i = int(secs * SR)
    m = min(len(x), len(out) - i)
    out[i:i + m] += x[:m]


def knock(r, freqs, decay, secs=0.05):
    n = int(secs * SR)
    t = np.arange(n) / SR
    x = sum(a * np.sin(2 * np.pi * f * r.uniform(0.95, 1.05) * t + r.uniform(0, 6.28)) for f, a in freqs)
    return x * np.exp(-t / decay) * np.minimum(1.0, t / 0.0008)


def cloth_pull(r):
    out = np.zeros(int(0.55 * SR))
    at(out, rub(r, 0.24, [0, 0.55, 0.9, 0.5, 0.1, 0], 420, 5200), 0.0)
    at(out, rub(r, 0.32, [0, 0.35, 0.8, 0.65, 0.3, 0], 380, 4400) * 0.85, r.uniform(0.17, 0.21))
    return out


def cloth_button(r):
    out = np.zeros(int(0.34 * SR))
    at(out, rub(r, 0.15, [0, 0.8, 0.5, 0.75, 0], 600, 6000, 95.0) * 0.8, 0.0)
    tug = r.uniform(0.125, 0.145)
    # (the tug: the cloth going taut, more felt than heard)
    at(out, band(r.standard_normal(int(0.05 * SR)), 140, 420) * np.exp(-np.arange(int(0.05 * SR)) / SR / 0.012) * 0.9, tug)
    at(out, knock(r, [(2100, 0.16), (3350, 0.10), (5200, 0.05)], 0.0035), tug + 0.004)
    at(out, rub(r, 0.13, [0, 0.45, 0.2, 0], 500, 4200) * 0.6, tug + 0.03)
    return out


def cloth_smooth(r):
    out = np.zeros(int(0.62 * SR))
    at(out, rub(r, 0.55, [0, 0.4, 0.75, 0.8, 0.55, 0.2, 0], 320, 3200, 55.0), 0.0)
    return out


def finish(x, level):
    x = signal.sosfilt(signal.butter(2, 90.0, "high", fs=SR, output="sos"), x)
    f = int(0.012 * SR)
    x[-f:] *= np.linspace(1, 0, f)
    w = int(LOUD_WIN * SR)
    loud = np.sqrt(np.convolve(x * x, np.ones(w) / w, "valid").max())
    x = x * (level / max(loud, 1e-9))
    return np.tanh(x / 0.6) * 0.6


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out = sys.argv[sys.argv.index("--out") + 1] if "--out" in sys.argv else os.path.join(root, "assets", "sfx")
    os.makedirs(out, exist_ok=True)
    for name, make in (("cloth_pull", cloth_pull), ("cloth_button", cloth_button), ("cloth_smooth", cloth_smooth)):
        for k in range(TAKES):
            r = np.random.default_rng(1227 + 31 * k + len(name) * 7)
            x = finish(make(r), LEVEL[name])
            p = os.path.join(out, name + ("" if k == 0 else "_%d" % (k + 1)) + ".wav")
            with wave.open(p, "wb") as w:
                w.setnchannels(1)
                w.setsampwidth(2)
                w.setframerate(SR)
                w.writeframes((x * 32767).astype("<i2").tobytes())
            sp = np.abs(np.fft.rfft(x)) ** 2
            fr = np.fft.rfftfreq(len(x), 1 / SR)
            print("%-18s %.2f s  peak %.3f  middle of its sound %d Hz" % (os.path.basename(p), len(x) / SR, np.abs(x).max(), (sp * fr).sum() / sp.sum()))


if __name__ == "__main__":
    main()

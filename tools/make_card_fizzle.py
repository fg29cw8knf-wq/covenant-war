#!/usr/bin/env python3
"""The card burning away as it's played (assets/sfx/card_fizzle.wav, 29 December):
the game's own fire flare (assets/sfx/fire_flare.ogg, a recording: SOURCES.md),
brought up short and bright, a scatter of sparks over it, and a thin glassy rise
under the end of it that leads into the film or the call.

    python3 tools/make_card_fizzle.py            # writes assets/sfx/card_fizzle.wav
"""
import os
import subprocess
import wave

import numpy as np

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RATE = 44100
SECS = 1.15
rng = np.random.default_rng(29)


def load(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "1", "-ar", str(RATE), "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).copy()


def band(x, lo, hi):
    f = np.fft.rfft(x)
    w = np.fft.rfftfreq(len(x), 1 / RATE)
    f *= 1 / (1 + (lo / np.maximum(w, 1)) ** 6) * 1 / (1 + (w / hi) ** 6)
    return np.fft.irfft(f, len(x))


n = int(RATE * SECS)
t = np.arange(n) / RATE
flare = load(os.path.join(HERE, "assets/sfx/fire_flare.ogg"))
start = int(np.argmax(np.abs(flare) > 0.12 * np.abs(flare).max()))
flare = flare[max(0, start - 600):][:n]
flare = np.pad(flare, (0, n - len(flare)))
flare = band(flare, 180, 9000)
flare /= np.abs(flare).max() + 1e-9
env = np.minimum(1, t / 0.05) * np.exp(-np.maximum(0, t - 0.32) * 5.5)
out = flare * env * 0.75
# the sparks: thick at first, then the last few
for _ in range(90):
    at = min(0.98, rng.gamma(2.0, 0.17)) * SECS
    k = int(at * RATE)
    length = int(RATE * rng.uniform(0.002, 0.011))
    if k + length >= n:
        continue
    snap = rng.normal(size=length) * np.exp(-np.arange(length) / (length * 0.22))
    out[k:k + length] += snap * rng.uniform(0.05, 0.24)
# the rise
for f0, f1, g in [(1320, 2640, 0.05), (1980, 3960, 0.035), (2637, 5274, 0.022)]:
    f = f0 * (f1 / f0) ** (np.clip((t - 0.25) / 0.7, 0, 1) ** 1.6)
    ph = 2 * np.pi * np.cumsum(f) / RATE
    out += np.sin(ph) * g * np.clip((t - 0.2) / 0.45, 0, 1) * np.clip((SECS - t) / 0.22, 0, 1)
out *= np.clip((SECS - t) / 0.12, 0, 1)
out = out / np.abs(out).max() * 0.62
with wave.open(os.path.join(HERE, "assets/sfx/card_fizzle.wav"), "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(RATE)
    w.writeframes((out * 32767).astype("<i2").tobytes())
print("card_fizzle.wav %.2f s, rms %.3f" % (SECS, float(np.sqrt(np.mean(out ** 2)))))

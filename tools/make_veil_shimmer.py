#!/usr/bin/env python3
"""Makes the stand-in veil_shimmer sound (29 November, Gary's yes to "a soft
shimmer sound when the Veilfox's veils flare as it casts"): heard with the
Veilfox's flare (DuelField3D._flare, FLARE_SOUND), over its psychic cast.
Until Gary makes his own (the prompt is on the Sounds tab of Still to Make):

  a breath of air drawn in (soft high noise, swelling over 0.12 s), glassy
  glints rising one after another (E6, G#6, B6, D#7 and E7, a little out of
  tune with each other and trembling, left and right in turn), and a soft
  low hum under them; about a second, two takes.

    python3 tools/make_veil_shimmer.py /tmp/veil   # writes veil_shimmer.wav, veil_shimmer_2.wav
    python3 tools/sfx_master.py /tmp/veil          # levelled into assets/sfx/
"""
import os, sys, wave
import numpy as np

SR = 44100
DUR = 1.1
NOTES = [1318.5, 1661.2, 1975.5, 2489.0, 2637.0]


def take(seed):
    rng = np.random.default_rng(seed)
    n = int(SR * DUR)
    t = np.arange(n) / SR
    out = np.zeros((n, 2))
    # the breath: high noise, band 2.5 to 7 kHz (difference of two smoothings)
    for k in range(2):
        x = rng.standard_normal(n)
        hi = x - np.convolve(x, np.ones(9) / 9, "same")
        band = np.convolve(hi, np.ones(3) / 3, "same")
        env = np.minimum(t / 0.12, 1.0) ** 2 * np.exp(-np.maximum(t - 0.12, 0) / 0.3)
        out[:, k] += band * env * 0.35
    # the glints
    order = rng.permutation(len(NOTES)) if seed % 2 else np.arange(len(NOTES))
    for i, idx in enumerate(order):
        f = NOTES[idx] * (1 + rng.uniform(-0.004, 0.004))
        at = 0.03 + i * rng.uniform(0.045, 0.07)
        u = np.maximum(t - at, 0)
        trem = 1 + 0.35 * np.sin(2 * np.pi * rng.uniform(9, 14) * u)
        env = (t >= at) * np.minimum(u / 0.01, 1) * np.exp(-u / rng.uniform(0.28, 0.42))
        tone = (np.sin(2 * np.pi * f * u) + 0.25 * np.sin(2 * np.pi * 2.01 * f * u)) * env * trem * rng.uniform(0.18, 0.28)
        pan = 0.25 if i % 2 else 0.75
        out[:, 0] += tone * (1 - pan) * 1.4
        out[:, 1] += tone * pan * 1.4
    # the hum under it
    hum = np.sin(2 * np.pi * np.cumsum(190 - 40 * np.minimum(t / 0.6, 1)) / SR)
    hum *= np.minimum(t / 0.15, 1) * np.exp(-np.maximum(t - 0.15, 0) / 0.35) * 0.18
    out += hum[:, None]
    fade = np.ones(n); fade[-int(0.12 * SR):] = np.linspace(1, 0, int(0.12 * SR))
    out *= fade[:, None]
    return out / (np.abs(out).max() + 1e-9) * 0.9


def write(path, y):
    with wave.open(path, "wb") as f:
        f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes((np.clip(y, -1, 1) * 32767).astype("<i2").tobytes())


out_dir = sys.argv[1] if len(sys.argv) > 1 else "/tmp/veil"
os.makedirs(out_dir, exist_ok=True)
for i, seed in enumerate([1171, 2027]):
    name = "veil_shimmer" + ("" if i == 0 else "_%d" % (i + 1))
    write(os.path.join(out_dir, name + ".wav"), take(seed))
    print("wrote", os.path.join(out_dir, name + ".wav"))

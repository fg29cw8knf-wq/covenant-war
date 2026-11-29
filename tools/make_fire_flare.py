#!/usr/bin/env python3
"""Makes the stand-in fire_flare sound (29 November, Gary's yes to "a short fire
whoosh under the flare when a fire creature strikes"): the burst of flame as a
Blazehound, an Infernal Warg or a Cinderpup lunges and its fire blazes up
(DuelField3D._flare, FIRE_FLARE). Until Gary makes his own (the prompt is on
the Sounds tab of Still to Make), this is it:

  a soft ignition thump (70 Hz falling to 45, gone in a fifth of a second),
  a rush of air whose pitch climbs to 1.8 kHz in 0.18 s and falls back
  (noise shaped frame by frame), a low roar under it, and embers crackling
  off through the tail; two takes, each its own noise.

    python3 tools/make_fire_flare.py /tmp/fire   # writes fire_flare.wav, fire_flare_2.wav
    python3 tools/sfx_master.py /tmp/fire        # levelled into assets/sfx/
"""
import os, sys, wave
import numpy as np

SR = 44100
DUR = 1.0


def shaped_noise(rng, fc_of, bw_of, n):
    """Noise whose spectrum, frame by frame, is a band round fc_of(t), bw_of(t) wide."""
    hop, win = 256, 1024
    x = rng.standard_normal(n + win)
    w = np.hanning(win)
    out = np.zeros(n + win)
    norm = np.zeros(n + win)
    f = np.fft.rfftfreq(win, 1 / SR)
    for start in range(0, n, hop):
        t = start / SR
        seg = np.fft.rfft(x[start:start + win] * w)
        fc, bw = fc_of(t), bw_of(t)
        g = np.exp(-0.5 * ((np.log(f + 1) - np.log(fc)) / np.log(1 + bw / fc)) ** 2)
        out[start:start + win] += np.fft.irfft(seg * g) * w
        norm[start:start + win] += w * w
    return (out / np.maximum(norm, 1e-6))[:n]


def take(seed):
    rng = np.random.default_rng(seed)
    n = int(SR * DUR)
    t = np.arange(n) / SR
    rise = 0.18
    fc = lambda u: 250 + 1550 * (u / rise) ** 0.7 if u < rise else 500 + 1300 * np.exp(-(u - rise) / 0.22)
    bw = lambda u: 900 + 600 * min(u / rise, 1.0)
    env = np.minimum(t / 0.05, 1.0) ** 1.5 * np.exp(-np.maximum(t - 0.15, 0) / 0.25)
    sides = []
    shared = shaped_noise(rng, fc, bw, n)
    for k in range(2):
        own = shaped_noise(rng, fc, bw, n)
        body = (0.75 * shared + 0.45 * own) * env
        # the roar: low noise under it, a touch longer
        low = np.cumsum(rng.standard_normal(n)); low -= np.convolve(low, np.ones(400) / 400, "same")
        low /= np.abs(low).max() + 1e-9
        roar = low * np.minimum(t / 0.06, 1.0) * np.exp(-np.maximum(t - 0.12, 0) / 0.32) * 0.55
        sides.append(body / (np.abs(body).max() + 1e-9) * 0.8 + roar)
    # the ignition: a thump at the start
    ph = 2 * np.pi * np.cumsum(70 - 25 * np.minimum(t / 0.2, 1)) / SR
    thump = np.sin(ph) * np.exp(-t / 0.06) * np.minimum(t / 0.004, 1) * 0.7
    # embers: short bright crackles through the tail
    crack = np.zeros(n)
    for _ in range(22):
        at = int(SR * rng.uniform(0.12, 0.92))
        ln = int(SR * rng.uniform(0.002, 0.008))
        burst = rng.standard_normal(ln) * np.exp(-np.arange(ln) / (ln / 4))
        burst = np.diff(burst, prepend=0)   # (bright: the lows taken off)
        a = rng.uniform(0.04, 0.16) * np.exp(-(at / SR - 0.12) / 0.35)
        crack[at:at + ln] += burst[: n - at] * a
    out = np.stack([s + thump + crack * (0.8 if i else 1.0) for i, s in enumerate(sides)], 1)
    fade = np.ones(n); fade[-int(0.08 * SR):] = np.linspace(1, 0, int(0.08 * SR))
    out *= fade[:, None]
    return out / (np.abs(out).max() + 1e-9) * 0.9


def write(path, y):
    with wave.open(path, "wb") as f:
        f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes((np.clip(y, -1, 1) * 32767).astype("<i2").tobytes())


out_dir = sys.argv[1] if len(sys.argv) > 1 else "/tmp/fire"
os.makedirs(out_dir, exist_ok=True)
for i, seed in enumerate([1171, 2026]):
    name = "fire_flare" + ("" if i == 0 else "_%d" % (i + 1))
    write(os.path.join(out_dir, name + ".wav"), take(seed))
    print("wrote", os.path.join(out_dir, name + ".wav"))

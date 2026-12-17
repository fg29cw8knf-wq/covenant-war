#!/usr/bin/env python3
"""Makes the two clapping sounds (17 December: the player claps first for Tam
and Nell, and the green follows): assets/sfx/clap.wav, one pair of hands, and
assets/sfx/clap_crowd.wav, a dozen pairs joining in and thinning out.

Synthesised: a clap is a few milliseconds of filtered noise with a sharp
attack and a short, bright tail. Run from the repo's root:
    python3 tools/make_claps.py
"""
import wave, struct
import numpy as np

RATE = 44100
rng = np.random.default_rng(1171)


def clap(bright=1.0, gain=1.0):
    n = int(RATE * 0.12)
    t = np.arange(n) / RATE
    noise = rng.standard_normal(n)
    # band-limited: a difference (highs) mixed with a short average (body)
    hi = np.diff(noise, prepend=0.0)
    body = np.convolve(noise, np.ones(6) / 6.0, mode="same")
    x = hi * 0.6 * bright + body * 0.8
    env = np.exp(-t * 55.0) + 0.5 * np.exp(-((t - 0.011) ** 2) / (2 * 0.004 ** 2))
    x = x * env
    # two palms never meet at once: a second, softer slap a few ms on
    d = int(RATE * 0.006)
    x[d:] += 0.5 * x[:-d]
    return x / np.max(np.abs(x)) * 0.8 * gain


def save(name, x):
    x = np.clip(x, -1.0, 1.0)
    with wave.open("assets/sfx/%s.wav" % name, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(v * 32767)) for v in x))
    print("wrote assets/sfx/%s.wav (%.2f s)" % (name, len(x) / RATE))


save("clap", np.concatenate([clap(), np.zeros(int(RATE * 0.05))]))

# the green: hands joining over the first second, steady, then thinning
secs = 3.6
out = np.zeros(int(RATE * secs))
for hands in range(14):
    start = rng.uniform(0.0, 0.9) if hands > 2 else rng.uniform(0.0, 0.2)
    stop = rng.uniform(2.2, 3.4)
    period = rng.uniform(0.26, 0.38)
    t = start
    g = rng.uniform(0.25, 0.6)
    b = rng.uniform(0.6, 1.3)
    while t < stop:
        c = clap(b, g)
        i = int(t * RATE)
        out[i:i + len(c)] += c[: max(0, len(out) - i)]
        t += period * rng.uniform(0.92, 1.08)
out = out / np.max(np.abs(out)) * 0.85
fade = int(RATE * 0.4)
out[-fade:] *= np.linspace(1.0, 0.0, fade)
save("clap_crowd", out)

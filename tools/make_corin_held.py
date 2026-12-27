#!/usr/bin/env python3
"""The evening's tune holding its breath, for as long as Corin's hand stays on
the hero's collar.

Gary, 27 December: "we can add the tension through the music with his hand on
the collar for the extra moment". It's his own piece (corin_evening): 27.5 s in
it hushes and comes to rest on a chord that wants to go home and hasn't yet
(A major, in a tune in D minor). That chord is drawn out here till it stands
still: each FREEZE of a second of it turned to its bare notes and laid over
itself again and again (the notes kept, what struck them let go of), and made
to go round without a join. The game takes the tune down under it, lets it
swell while the hand is there, stops it as he lets go, and picks the tune up
where the chord goes home (Music.hold_on, hold_off; AshfordDay.COLLAR_*).

    python3 tools/make_corin_held.py [--look]

Reads assets/audio/music/corin_evening.ogg, writes corin_held.ogg beside it.
`--look` says what notes are in it, how loud it is and how clean its join.
Stands in for a piece of Gary's: `corin_collar.ogg`, once there's one, plays
instead.
"""
import os
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
DIR = os.path.join(os.path.dirname(HERE), "assets", "audio", "music")
SR = 44100
FROM, TO = 27.9, 30.2     # the chord at rest (s into the tune: at 30.3 it gathers itself to go on)
FREEZE = 0.75             # how much of it at a time (s)
LONG, CROSS = 16.0, 4.0   # how long it goes round in, and how much of that is the join
LEVEL = -21.0             # dB, over the whole of it (the tune is -16 to -24)


def main():
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", os.path.join(DIR, "corin_evening.ogg"), "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"], stdout=subprocess.PIPE, check=True).stdout
    x = np.frombuffer(raw, np.float32).reshape(-1, 2)[int(FROM * SR):int(TO * SR)]
    n = int(FREEZE * SR) // 2 * 2
    win = np.hanning(n + 1)[:n]
    hop = n // 4
    total = int((LONG + CROSS) * SR) + n
    out = np.zeros((total, 2))
    norm = np.zeros(total)
    rng = np.random.default_rng(27)
    f = np.fft.rfftfreq(n, 1 / SR)
    # (nothing under the lowest string, and the top softened: the scrape and
    # the breath of it spread out would be a hiss)
    tone = 1 / (1 + (70 / np.maximum(f, 1)) ** 6) / (1 + (f / 3800) ** 3)
    steps = (total - n) // hop
    for i in range(steps + 1):
        # there and back through the chord, slowly
        u = 0.5 - 0.5 * np.cos(2 * np.pi * i / steps * 2)
        at = int(u * (len(x) - n))
        mag = np.abs(np.fft.rfft(x[at:at + n] * win[:, None], axis=0)) * tone[:, None]
        ph = np.exp(1j * rng.uniform(0, 2 * np.pi, (len(f), 1)))   # (the same for both ears: it stays where it was)
        side = np.exp(1j * rng.uniform(-0.6, 0.6, (len(f), 2)))
        y = np.fft.irfft(mag * ph * side, n, axis=0)
        out[i * hop:i * hop + n] += y * win[:, None]
        norm[i * hop:i * hop + n] += win ** 2
    out = (out / np.maximum(norm, 0.2)[:, None])[n // 2:]
    # its unevenness evened (random phases beat): held to a slow line
    k = int(0.4 * SR)
    env = np.sqrt(np.convolve((out ** 2).mean(1), np.hanning(k) / np.hanning(k).sum(), "same"))
    out /= np.maximum(env, env.max() * 0.05)[:, None]
    # round without a join: the end laid over the beginning
    a, c = int(LONG * SR), int(CROSS * SR)
    loop = out[:a].copy()
    r = np.sin(np.linspace(0, np.pi / 2, c))[:, None]
    loop[:c] = out[:c] * r + out[a:a + c] * np.sqrt(1 - r ** 2)
    loop *= 10 ** (LEVEL / 20) / np.sqrt((loop ** 2).mean())
    loop = np.tanh(loop / 0.9) * 0.9
    path = os.path.join(DIR, "corin_held.ogg")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ac", "2", "-ar", str(SR), "-i", "-", "-c:a", "libvorbis", "-q:a", "5", path], input=loop.astype(np.float32).tobytes(), check=True)
    print("%.1f s, %.1f dB, highest %.2f, written to %s" % (len(loop) / SR, 20 * np.log10(np.sqrt((loop ** 2).mean())), np.abs(loop).max(), os.path.relpath(path)))
    if "--look" in sys.argv:
        m = loop.mean(1)
        s = np.abs(np.fft.rfft(m * np.hanning(len(m))))
        ff = np.fft.rfftfreq(len(m), 1 / SR)
        names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        pc = np.zeros(12)
        ok = (ff > 60) & (ff < 2500)
        np.add.at(pc, (np.round(12 * np.log2(ff[ok] / 440) + 69).astype(int)) % 12, s[ok] ** 2)
        print("notes:", ", ".join("%s %.0f%%" % (names[i], 100 * pc[i] / pc.sum()) for i in np.argsort(-pc)[:6]))
        step = np.abs(loop[0] - loop[-1]).max()
        print("the join: a step of %.4f (the most between any two samples is %.4f)" % (step, np.abs(np.diff(loop, axis=0)).max()))
        w = SR // 2
        lv = [20 * np.log10(np.sqrt((loop[i:i + w] ** 2).mean())) for i in range(0, len(loop) - w, w)]
        print("level, half second by half second: %.1f to %.1f dB" % (min(lv), max(lv)))


if __name__ == "__main__":
    main()

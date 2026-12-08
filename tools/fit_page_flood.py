#!/usr/bin/env python3
"""Gary's swell under the flood of light before Orlanthe's film (8 December:
his yes to "a short rising sound under the flood of light ... a swell that
stops dead as the film's own sound comes in", made in AI Music Lab from the
title, style and prompt in docs/card-prompts.md and sent as
f05220ea-Page_Flood.mp3).

    python3 -I tools/fit_page_flood.py <his Page_Flood.mp3>
    python3 -I tools/fit_page_flood.py <his Page_Flood.mp3> --out /tmp/fitted

AI Music Lab makes music, not effects: what came back is 48.7 s of it, in
B flat over a low drone, with a deep boom every ten seconds or so. Nobody
here can hear it, so it was read by its level, twentieth by twentieth of a
second, band by band, and by its notes. The swell he asked for is how it
opens: out of silence one glassy note, the F above the treble staff (699 Hz,
with its own octave and twelfth over it and nothing else), comes up softly
from 0.85 s, breathes at 1.58 s, and comes up again, stronger, to its height
at 1.93 s, where the piece's first boom (all under 250 Hz) lands and the
note is gone in a twentieth of a second. That note is the cut:

    0.85 to 2.02 s of it: 1.17 s, its height 1.08 s in (PEAK, which
        WhiteSky.FLOOD_PEAK must match: the game starts it that long before
        the screen is white)
    what's under 300 Hz taken off: there's nothing of the note there (it's
        35 dB down), only the start of the boom, which the prompt asked not
        to have and which would sit under the film's own first low note
    its own dying away kept (it has all but stopped by 2.0 s), a fade over
        the last 70 ms under it, and 40 ms in at the start
    both channels summed, and levelled as the page's other sounds are: its
        loudest twelfth of a second at LEVEL_DB (rite_cast and light_wave are
        at -12)

Nothing else: no reverb, nothing mixed in, no change of pitch or speed.

Why this and not the bright swell at 13.4 to 15.2 s, which is fuller: that
one is a chord on B flat, and the film opens on a low E (E, B, G), as far
from B flat as two notes can be. A lone F sits in the duel music's own key
(C minor: its fourth) and falls a semitone to the film's E.

The whole piece is kept as assets/audio/source/page_flood.mp3 (not in the
builds). Writes assets/sfx/page_flood.ogg (mono, 44.1 kHz, as the others).
Needs ffmpeg, numpy and scipy; then `godot --headless --import` for its
.import.
"""
import os
import shutil
import subprocess
import sys
import tempfile
import wave

import numpy as np
from scipy import signal

START = 0.85
END = 2.02
PEAK = 1.08          # its height, from START (s)
HIGH_PASS = 300.0    # Hz
FADE_IN = 0.04
FADE_OUT = 0.07
LEVEL_DB = -13.0     # its loudest twelfth of a second
PAD = 0.3            # filtered with this much either side, then cut

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def db(a):
    return 20.0 * np.log10(max(float(np.sqrt(np.mean(a * a))), 1e-9))


def loudest_twelfth(x, sr):
    win = int(sr / 12)
    return max(db(x[i:i + win]) for i in range(0, max(1, len(x) - win), max(1, win // 4)))


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args:
        print(__doc__)
        return 2
    out_dir = os.path.join(ROOT, "assets", "sfx")
    if "--out" in sys.argv:
        out_dir = sys.argv[sys.argv.index("--out") + 1]
        args = [a for a in args if a != out_dir]
    src = args[0]
    os.makedirs(out_dir, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        raw = os.path.join(tmp, "raw.wav")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-ac", "2", "-ar", "48000", "-c:a", "pcm_s16le", raw], check=True)
        w = wave.open(raw)
        sr = w.getframerate()
        x = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).reshape(-1, 2).astype(np.float64) / 32768.0
        mono = x.mean(axis=1)
        a, b = int((START - PAD) * sr), int((END + PAD) * sr)
        seg = signal.sosfiltfilt(signal.butter(4, HIGH_PASS, btype="high", fs=sr, output="sos"), mono[a:b])
        cut = seg[int(PAD * sr):int(PAD * sr) + int((END - START) * sr)].copy()
        n_in, n_out = int(FADE_IN * sr), int(FADE_OUT * sr)
        cut[:n_in] *= 0.5 - 0.5 * np.cos(np.linspace(0.0, np.pi, n_in))
        cut[-n_out:] *= 0.5 + 0.5 * np.cos(np.linspace(0.0, np.pi, n_out))
        gain = LEVEL_DB - loudest_twelfth(cut, sr)
        cut *= 10.0 ** (gain / 20.0)
        peak = float(np.abs(cut).max())
        if peak > 0.97:
            cut *= 0.97 / peak
        height = (int(np.argmax(np.convolve(cut * cut, np.ones(int(sr * 0.02)), "same"))) / sr)
        fitted = os.path.join(tmp, "fit.wav")
        o = wave.open(fitted, "wb")
        o.setnchannels(1)
        o.setsampwidth(2)
        o.setframerate(sr)
        o.writeframes((np.clip(cut, -1.0, 1.0) * 32767.0).astype(np.int16).tobytes())
        o.close()
        dest = os.path.join(out_dir, "page_flood.ogg")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", fitted, "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "5", dest], check=True)
    print("page_flood.ogg: %.2f s, raised %.1f dB, its loudest twelfth %.1f dB, peak %.2f, its height %.2f s in (PEAK %.2f)" % (
        len(cut) / sr, gain, loudest_twelfth(cut, sr), float(np.abs(cut).max()), height, PEAK))
    if out_dir == os.path.join(ROOT, "assets", "sfx"):
        kept = os.path.join(ROOT, "assets", "audio", "source", "page_flood.mp3")
        if os.path.abspath(src) != kept:
            shutil.copyfile(src, kept)
        print("kept whole: assets/audio/source/page_flood.mp3")
    return 0


if __name__ == "__main__":
    sys.exit(main())

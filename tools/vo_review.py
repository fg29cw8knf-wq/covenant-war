#!/usr/bin/env python3
"""Listens to every voice line the game plays and measures how it was said,
for the story critic's ear (7 December, Gary: "check with the critics does the
audio sound right does it have the right emotion and said right for each line
to be most effective").

A critic can't hear. This writes down what a listener would: for each
recording in assets/audio/vo (the lines in docs/script/vo_lines.md, by their
id or their name; the old opening's vo_NN files are left out, as the game now
plays Gary's own film with its narration in it):

  - the words heard (faster-whisper, small.en), against the words written:
    words dropped, added or changed;
  - its length and pace (words a second, with the pauses left out), and every
    pause of a quarter-second or more, where it falls;
  - its pitch (the voice's middle, in semitones against that speaker's own
    middle across all their lines, and its range), its loudness (against the
    speaker's own), and how much of it is voiced (a whisper is mostly not);
  - word by word: each word's loudness, pitch and length against the line's
    own, so the stressed words show (marked *), and whether the line ends
    falling or rising.

Writes docs/audio-checks/vo_review.json and vo_review.md (the table the
critic reads).

    pip install faster-whisper librosa soundfile   (once)
    python3 tools/vo_review.py [only this id or name ...]
"""
import json
import os
import re
import sys

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VO = os.path.join(ROOT, "assets", "audio", "vo")
SHEET = os.path.join(ROOT, "docs", "script", "vo_lines.md")
OUT_JSON = os.path.join(ROOT, "docs", "audio-checks", "vo_review.json")
OUT_MD = os.path.join(ROOT, "docs", "audio-checks", "vo_review.md")
SR = 16000
PAUSE = 0.25


def sheet_lines():
    """id or name -> {no, who, text, section}"""
    out = {}
    section = ""
    for line in open(SHEET, encoding="utf-8"):
        if line.startswith("## "):
            section = line[3:].strip()
        elif line.startswith("### "):
            section = section.split(" / ")[0] + " / " + line[4:].strip()
        m = re.match(r"\| (\d{4}) \| ([^|]+) \| (.+) \| `([^`]+)` \|\s*$", line)
        if not m:
            continue
        text = re.sub(r"\s*\*\([^)]*\)\*", "", m.group(3)).strip()
        text = re.sub(r"\s*\*\(.*$", "", text).strip()
        out[m.group(4)] = {"no": m.group(1), "who": m.group(2).strip(), "text": text, "section": section}
    return out


## Lines said with a recording named outright that the sheet doesn't list
## (scripts/duel_ui/story_loss.gd: Morrowen when a story duel is lost).
EXTRA = {
    "morrowen_loss_02": {"no": "L002", "who": "Morrowen", "text": "No. I have it written differently.", "section": "A story duel lost (story_loss.gd)"},
    "morrowen_loss_03": {"no": "L003", "who": "Morrowen", "text": "Not like that. Again.", "section": "A story duel lost (story_loss.gd)"},
    "morrowen_loss_04": {"no": "L004", "who": "Morrowen", "text": "That isn't what's in my ledger.", "section": "A story duel lost (story_loss.gd)"},
}


def files():
    for dirpath, _dirs, names in os.walk(VO):
        for n in sorted(names):
            stem, ext = os.path.splitext(n)
            if ext not in (".ogg", ".mp3", ".wav"):
                continue
            if re.match(r"vo_\d", stem):
                continue   # (the old in-game opening's narration: not played now)
            yield stem, os.path.join(dirpath, n)


def words_of(text):
    return re.findall(r"[a-z0-9']+", text.lower().replace("’", "'"))


def diff(want, got):
    """Word-level differences: (kind, written, heard)."""
    import difflib
    sm = difflib.SequenceMatcher(a=want, b=got, autojunk=False)
    out = []
    for op, a0, a1, b0, b1 in sm.get_opcodes():
        if op == "equal":
            continue
        out.append((op, " ".join(want[a0:a1]), " ".join(got[b0:b1])))
    return out


def semis(f, ref):
    return 12.0 * np.log2(f / ref)


## Each speaker's pitch range for the tracker (Hz).
RANGE = {"bram": (60.0, 320.0), "hunter": (50.0, 300.0), "herald": (60.0, 350.0), "narrator": (70.0, 400.0),
         "morrowen": (90.0, 480.0), "morrowen_loss": (90.0, 480.0), "solmaris": (100.0, 520.0), "nell": (120.0, 650.0)}


def analyse(path, model, speaker=""):
    import librosa
    y, _ = librosa.load(path, sr=SR, mono=True)
    dur = len(y) / SR
    segs, _info = model.transcribe(y.astype(np.float32), language="en", word_timestamps=True, beam_size=5, vad_filter=False,
                                   condition_on_previous_text=False)
    words = []
    for s in segs:
        for w in (s.words or []):
            words.append({"w": w.word.strip(), "t0": float(w.start), "t1": float(w.end)})
    heard = " ".join(w["w"] for w in words)
    # pitch and voicing (Praat's: the pYIN tracker found Bram's rough voice
    # all but unvoiced; a speaker's own range keeps it off octave errors)
    import parselmouth
    snd = parselmouth.Sound(y.astype(np.float64), sampling_frequency=SR)
    lo, hi = RANGE.get(speaker, (60.0, 450.0))
    pt = snd.to_pitch_ac(time_step=0.01, pitch_floor=lo, pitch_ceiling=hi, octave_jump_cost=0.6)
    f0 = pt.selected_array["frequency"].astype(float)
    f0[f0 <= 0.0] = np.nan
    times = pt.xs()
    rms_t = librosa.feature.rms(y=y, frame_length=640, hop_length=160)[0]
    rt = librosa.times_like(rms_t, sr=SR, hop_length=160)
    db = np.interp(times, rt, 20 * np.log10(rms_t + 1e-9))
    loud = db > (np.max(db) - 40.0)
    voiced = ~np.isnan(f0)
    speech_frames = loud.sum()
    voiced_share = float((voiced & loud).sum() / max(1, speech_frames))
    f0v = f0[voiced & loud]
    # each word
    per = []
    for w in words:
        sel = (times >= w["t0"]) & (times <= w["t1"])
        fw = f0[sel & voiced & ~np.isnan(f0)]
        per.append({"w": w["w"], "t0": round(w["t0"], 2), "t1": round(w["t1"], 2),
                    "db": float(np.percentile(db[sel], 90)) if sel.any() else -90.0,
                    "f0": float(np.median(fw)) if fw.size else None,
                    "len": round(w["t1"] - w["t0"], 2)})
    # pauses between words
    pauses = []
    for a, b in zip(words, words[1:]):
        g = b["t0"] - a["t1"]
        if g >= PAUSE:
            pauses.append({"after": a["w"], "secs": round(g, 2)})
    spoken = sum(w["t1"] - w["t0"] for w in words)
    # the end: pitch over the last word against the word before it
    end = ""
    vw = [p for p in per if p["f0"]]
    if len(vw) >= 2:
        d = semis(vw[-1]["f0"], vw[-2]["f0"])
        end = "falls" if d < -1.0 else ("rises" if d > 1.0 else "level")
    return {
        "secs": round(dur, 2),
        "heard": heard,
        "words": per,
        "pauses": pauses,
        "rate": round(len(words) / spoken, 2) if spoken > 0 else 0.0,
        "f0_med": float(np.median(f0v)) if f0v.size else None,
        "f0_range": float(semis(np.percentile(f0v, 90), np.percentile(f0v, 10))) if f0v.size > 5 else None,
        "db": float(np.percentile(db[loud], 90)) if loud.any() else -90.0,
        "voiced": round(voiced_share, 2),
        "end": end,
    }


def main():
    from faster_whisper import WhisperModel
    only = set(sys.argv[1:])
    lines = sheet_lines()
    lines.update(EXTRA)
    model = WhisperModel("small.en", device="cpu", compute_type="int8")
    rows = []
    unused = []
    for stem, path in files():
        if only and stem not in only:
            continue
        speaker = os.path.basename(os.path.dirname(path))
        if speaker == "vo":
            speaker = stem.rsplit("_", 1)[0]
        ln = lines.get(stem)
        if ln is None:
            unused.append(os.path.relpath(path, ROOT))
            continue
        a = analyse(path, model, speaker)
        a.update({"id": stem, "speaker": speaker, "no": ln["no"], "who": ln["who"], "text": ln["text"],
                  "section": ln["section"], "file": os.path.relpath(path, ROOT)})
        a["diff"] = diff(words_of(ln["text"].replace("{name}", "")), words_of(a["heard"]))
        rows.append(a)
        print("%s %-10s %5.2fs  %s" % (ln["no"], speaker, a["secs"], a["heard"]), flush=True)
    # each speaker's own middle, for the pitch and loudness against it
    by = {}
    for r in rows:
        by.setdefault(r["speaker"], []).append(r)
    for sp, rs in by.items():
        f = [r["f0_med"] for r in rs if r["f0_med"]]
        ref_f = float(np.median(f)) if f else None
        ref_db = float(np.median([r["db"] for r in rs]))
        for r in rs:
            r["pitch_vs_own"] = round(semis(r["f0_med"], ref_f), 1) if (r["f0_med"] and ref_f) else None
            r["loud_vs_own"] = round(r["db"] - ref_db, 1)
            # the stressed words: louder and higher than the line's own run
            vals = [w for w in r["words"] if w["f0"]]
            if len(r["words"]) >= 2:
                mdb = np.median([w["db"] for w in r["words"]])
                mf = np.median([w["f0"] for w in vals]) if vals else None
                for w in r["words"]:
                    score = (w["db"] - mdb) / 3.0 + ((semis(w["f0"], mf) / 2.0) if (w["f0"] and mf) else 0.0)
                    w["stress"] = bool(score > 1.0)
    rows.sort(key=lambda r: r["no"])
    os.makedirs(os.path.dirname(OUT_JSON), exist_ok=True)
    with open(OUT_JSON, "w", encoding="utf-8") as f:
        json.dump(rows, f, indent=1, default=float)
    with open(OUT_MD, "w", encoding="utf-8") as f:
        f.write("# The voice lines, as recorded (tools/vo_review.py)\n\n")
        f.write("What a listener hears in each recording, measured: the words heard against the words written, "
                "length and pace, pauses, pitch and loudness against the same speaker's other lines, how much is "
                "voiced (a whisper is mostly not), the stressed words (marked *) and how the line ends.\n\n")
        for r in rows:
            f.write("### %s %s: \"%s\"\n\n" % (r["no"], r["who"], r["text"]))
            f.write("- Where: %s. File: `%s`\n" % (r["section"], r["file"]))
            f.write("- Heard: \"%s\"%s\n" % (r["heard"], "" if not r["diff"] else "  **differs:** " + "; ".join(
                "%s '%s' → '%s'" % (k, a, b) for k, a, b in r["diff"])))
            f.write("- %.2f s, %.1f words a second; pauses: %s\n" % (r["secs"], r["rate"], ", ".join(
                "%.2f s after '%s'" % (p["secs"], p["after"]) for p in r["pauses"]) or "none"))
            f.write("- Pitch %s semitones against %s's own middle, range %s semitones; loudness %+.1f dB against "
                    "%s's own; voiced %d%%; ends %s\n" % (
                        ("%+.1f" % r["pitch_vs_own"]) if r["pitch_vs_own"] is not None else "?", r["speaker"],
                        ("%.1f" % r["f0_range"]) if r["f0_range"] is not None else "?", r["loud_vs_own"],
                        r["speaker"], int(r["voiced"] * 100), r["end"] or "?"))
            f.write("- Word by word: %s\n\n" % " ".join(
                "%s%s" % (w["w"], "*" if w.get("stress") else "") for w in r["words"]))
        if unused:
            f.write("## Recordings no line plays\n\nIn the game's folder but said by nothing (their lines' words have "
                    "changed since, or the lines were cut): %s\n" % ", ".join("`%s`" % u for u in unused))
    print("wrote", OUT_MD)


if __name__ == "__main__":
    main()

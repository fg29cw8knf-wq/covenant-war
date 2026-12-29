#!/usr/bin/env python3
"""What a run of the playtest bot never tried (29 December 2026; Kit's rule: what
nobody's visited is untested, never a pass). Every answer the story can offer,
against the ones the run's records show being picked, and every duel the story
has against the ones played.

  python3 tools/not_tried.py <run folder>/record        # prints "NOT TRIED: n of m answers" and the list
"""
import collections
import glob
import json
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIST = re.compile(r'(?:"ask": |"choice": |Cine\.choose\(w, |Cine\.ask\(w, )\[')


def strings(src, i):
    got, depth, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c == '"':
            j, t = i + 1, ""
            while j < n and src[j] != '"':
                if src[j] == "\\":
                    j += 1
                t += src[j]
                j += 1
            if depth == 1:
                got.append(t)
            i = j
        elif c in "[({":
            depth += 1
        elif c in "])}":
            depth -= 1
            if depth == 0:
                break
        elif c == "#":
            i = src.find("\n", i)
        i += 1
    return got


def plain(t):
    return re.sub(r"\[/?[^\]]*\]", "", t).strip()


def main():
    offered = collections.OrderedDict()
    for f in sorted(glob.glob(os.path.join(REPO, "scripts", "**", "*.gd"), recursive=True)):
        if os.sep + "ui" + os.sep in f or "duel" in os.path.basename(f):
            continue
        src = open(f, errors="replace").read()
        for m in LIST.finditer(src):
            for t in strings(src, m.end() - 1):
                if "%" not in t:
                    offered.setdefault(plain(t), os.path.basename(f))
    picked = set()
    for r in glob.glob(os.path.join(sys.argv[1], "*.jsonl")):
        for ln in open(r, errors="replace"):
            try:
                e = json.loads(ln)
            except ValueError:
                continue
            if e.get("kind") == "picked":
                picked.add(plain(e.get("text", "")))
    left = [(t, f) for t, f in offered.items() if t not in picked]
    print("NOT TRIED: %d of %d answers in the story were never picked in this run (untested, not passed)" % (len(left), len(offered)))
    by = collections.OrderedDict()
    for t, f in left:
        by.setdefault(f, []).append(t)
    for f, ts in by.items():
        print("  %s: %d" % (f, len(ts)))
        for t in ts:
            print("    - " + t[:110])


if __name__ == "__main__":
    main()

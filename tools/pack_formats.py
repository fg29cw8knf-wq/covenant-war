#!/usr/bin/env python3
"""Counts the compressed pictures in an exported app's pack by format, and
checks the one set the app needs is all there (21 December: the Mac app had
carried every picture twice, BPTC/S3TC and ASTC/ETC2, though a Mac only
reads the first; the macOS preset now exports that set alone).

    python3 tools/pack_formats.py <app zip or .pck> <needed: bptc | astc> [preset]

"bptc" (the Mac): every picture whose .import names a BPTC or S3TC file must
be in the pack; "astc" (the iPhone): every ASTC or ETC2 one. Prints the
counts and sizes of each format; exit 1 if a needed picture is missing.
Pictures the preset leaves out (its exclude_filter) aren't needed.
"""
import collections
import fnmatch
import glob
import os
import re
import sys
import tempfile
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pck_list  # noqa: E402

SETS = {"bptc": ("bptc", "s3tc"), "astc": ("astc", "etc2")}


def pack_entries(path):
    if not path.endswith(".zip"):
        return list(pck_list.entries(path))
    z = zipfile.ZipFile(path)
    names = [n for n in z.namelist() if n.endswith(".pck")]
    if not names:
        return []
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "app.pck")
        with z.open(names[0]) as src, open(p, "wb") as dst:
            while True:
                b = src.read(1 << 22)
                if not b:
                    break
                dst.write(b)
        return list(pck_list.entries(p))


def excluded(preset):
    if not preset:
        return []
    text = open("export_presets.cfg", encoding="utf-8").read()
    for block in text.split("[preset.")[1:]:
        if re.search(r'^name="%s"$' % re.escape(preset), block, re.M):
            m = re.search(r'^exclude_filter="(.*)"$', block, re.M)
            return [p.strip() for p in m.group(1).split(",")] if m else []
    return []


def needed(kinds, skip):
    out = set()
    for imp in glob.glob("**/*.import", recursive=True):
        if imp.startswith(".godot") or imp.startswith("build"):
            continue
        if any(fnmatch.fnmatch(imp[:-len(".import")], p) for p in skip):
            continue
        with open(imp, encoding="utf-8", errors="replace") as f:
            for line in f:
                m = re.match(r'path\.(\w+)="res://(.+)"', line.strip())
                if m and m.group(1) in kinds:
                    out.add(m.group(2))
    return out


def main():
    path, want = sys.argv[1], sys.argv[2]
    skip = excluded(sys.argv[3] if len(sys.argv) > 3 else "")
    entries = pack_entries(path)
    have = {n.replace("res://", "").lstrip("/") for n, _s in entries}
    count = collections.Counter()
    size = collections.Counter()
    for n, s in entries:
        m = re.search(r"\.(bptc|s3tc|astc|etc2)\.ctex$", n)
        if m:
            count[m.group(1)] += 1
            size[m.group(1)] += s
    print("Pictures in the pack: " + ", ".join(
        "%s %d (%.0f MB)" % (k, count[k], size[k] / 1e6) for k in ("bptc", "s3tc", "astc", "etc2")))
    missing = sorted(p for p in needed(SETS[want], skip) if p not in have)
    if missing:
        print("%d %s pictures missing from the pack, e.g. %s" % (len(missing), want, missing[:5]))
        return 1
    print("Every %s picture the app needs is in its pack." % "/".join(SETS[want]))
    return 0


if __name__ == "__main__":
    sys.exit(main())

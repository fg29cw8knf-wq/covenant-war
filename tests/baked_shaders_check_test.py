#!/usr/bin/env python3
"""Checks tools/baked_shaders_check.py, which keeps a baked app with shaders
the app can't read off the releases (21 December, Gary's Mac: "it just closed
the app").

    python3 tests/baked_shaders_check_test.py

It reads three real files from that day's baked Mac app (tests/baked_shaders:
one whole, BestFitNormalShaderRD's; two of the placeholders Godot 4.7.2's
baker wrote, the FSR2 luminance pass's one and the depth pass's two), then
packs made here: a whole one, one with a placeholder third in its group (the
scene shader's that closed the app), one cut short, one with a variant not
baked (size 0: the app makes that one itself, cleanly, so it's no fault), one
in another Godot's layout, and the same pack inside a zip and a folder, as
the Mac and iPhone builds hand theirs over. Prints PASS or FAIL for each,
then "BAKED SHADERS CHECK TEST: ok" (or how many failed), and exits 1 if any
failed.
"""
import os
import struct
import subprocess
import sys
import tempfile
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(ROOT, "tools"))
import baked_shaders_check as check  # noqa: E402

DATA = os.path.join(HERE, "baked_shaders")
failed = 0


def expect(what, ok, detail=""):
    global failed
    print("%s: %s%s" % ("PASS" if ok else "FAIL", what, (" (" + detail + ")") if detail and not ok else ""))
    if not ok:
        failed += 1


def read(name):
    with open(os.path.join(DATA, name), "rb") as f:
        return f.read()


def variants_of(cache):
    """The variants' bytes of a baked shader file."""
    count = struct.unpack_from("<I", cache, 8)[0]
    at = 12
    out = []
    for _ in range(count):
        size = struct.unpack_from("<I", cache, at)[0]
        out.append(cache[at + 4:at + 4 + size])
        at += 4 + size
    return out


def cache_of(variants):
    out = b"GDSC" + struct.pack("<II", 4, len(variants))
    for v in variants:
        out += struct.pack("<I", len(v)) + v
    return out


def pack_of(files):
    """A Godot 4 pack (format 3) holding `files`: {name: bytes}."""
    names = sorted(files)
    head = 4 + 28 + 8 + 16 * 4
    body = b""
    offsets = {}
    for n in names:
        offsets[n] = len(body)
        body += files[n] + b"\0" * (-len(files[n]) % 16)
    directory = struct.pack("<I", len(names))
    for n in names:
        raw = n.encode()
        raw += b"\0" * (-len(raw) % 4)
        directory += struct.pack("<I", len(raw)) + raw + struct.pack("<QQ", offsets[n], len(files[n])) + b"\0" * 16 + struct.pack("<I", 0)
    return b"GDPC" + struct.pack("<IIIIIQ", 3, 4, 7, 2, 0, head) + struct.pack("<Q", head + len(body)) + b"\0" * 64 + body + directory


def run(path):
    r = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "baked_shaders_check.py"), path], capture_output=True, text=True)
    return r.returncode, r.stdout


def main():
    whole = read("whole.metal.cache")
    one = read("placeholder_one.metal.cache")
    two = read("placeholder_two.metal.cache")

    # the real files
    found = check.check_cache_file(whole)
    expect("a real baked shader reads through, with its name", len(found) == 1 and found[0][1] is None and found[0][3] and found[0][2].startswith("BestFitNormal"), repr(found))
    found = check.check_cache_file(one)
    expect("a real placeholder is seen for what it is", len(found) == 1 and found[0][1] is not None and found[0][1][0] == "placeholder", repr(found))
    found = check.check_cache_file(two)
    expect("both of a file's two placeholders are seen", [f[1][0] if f[1] else None for f in found] == ["placeholder", "placeholder"], repr(found))
    expect("a placeholder's name is still read", found[0][2].startswith("Fsr2ReconstructPreviousDepth"), found[0][2])

    good = variants_of(whole)[0]
    hole = variants_of(one)[0]
    # (as Godot's own reading would go: the header's right, and it runs out
    # among the uniforms, where the placeholder has nothing after each)
    magic, _v, fmt, _fv, shaders = struct.unpack_from("<5I", hole, 0)
    expect("the placeholder is a Metal container with no code inside", magic == check.CONTAINER_MAGIC and fmt == check.METAL_FORMAT and shaders == 0)

    with tempfile.TemporaryDirectory() as tmp:
        def packed(name, files):
            p = os.path.join(tmp, name)
            with open(p, "wb") as f:
                f.write(pack_of(files))
            return p

        base = ".godot/shader_cache/SceneForwardClusteredShaderRD/%s/%s.metal.cache"
        other = {"scripts/main.gdc": b"not a shader", ".godot/imported/x.ctex": b"GST2 picture"}

        p = packed("whole.pck", dict(other, **{base % ("a" * 64, "1" * 40): cache_of([good, good, good])}))
        code, out = run(p)
        expect("a pack of whole shaders passes", code == 0 and "can read them all" in out, out)

        # the scene shader's advanced group as it was: the third a placeholder
        p = packed("placeholder.pck", dict(other, **{
            base % ("a" * 64, "1" * 40): cache_of([good, good, good]),
            base % ("b" * 64, "1" * 40): cache_of([good, good, hole, good, good, hole])}))
        code, out = run(p)
        expect("a pack with placeholders is refused", code == 1 and "2 empty placeholders" in out and "in 1 files" in out, out)
        expect("and it says which variant of its group", "variant 2 of its group" in out and "variant 5 of its group" in out, out)

        p = packed("cut.pck", {base % ("a" * 64, "1" * 40): cache_of([good, good[:len(good) - 40]])})
        code, out = run(p)
        expect("a shader cut short is refused", code == 1 and "1 damaged" in out, out)

        p = packed("gap.pck", {base % ("a" * 64, "1" * 40): cache_of([good, b"", good])})
        code, out = run(p)
        expect("a variant that isn't baked is no fault", code == 0 and "2 shaders in them" in out, out)

        later = good[:4] + struct.pack("<I", 3) + good[8:]            # another container version
        empty = later[:16] + struct.pack("<I", 0) + later[20:]        # ... with no code inside
        p = packed("later.pck", {base % ("a" * 64, "1" * 40): cache_of([later])})
        code, out = run(p)
        expect("another Godot's layout isn't read through, and says so", code == 0 and "another Godot's layout" in out, out)
        p = packed("later_empty.pck", {base % ("a" * 64, "1" * 40): cache_of([later, empty])})
        code, out = run(p)
        expect("but one with no code inside is still refused", code == 1 and "1 empty placeholders" in out, out)

        p = packed("none.pck", other)
        code, out = run(p)
        expect("a pack with nothing baked passes", code == 0 and "no shaders are baked" in out, out)

        # as the builds hand theirs over: the Mac's app in a zip, the phone's in a folder
        bad = os.path.join(tmp, "placeholder.pck")
        z = os.path.join(tmp, "CovenantWar.zip")
        with zipfile.ZipFile(z, "w") as zf:
            zf.write(bad, "The Covenant War.app/Contents/Resources/The Covenant War.pck")
            zf.writestr("The Covenant War.app/Contents/Info.plist", "<plist/>")
        code, out = run(z)
        expect("the pack inside the Mac app's zip is found and refused", code == 1 and "2 empty placeholders" in out, out)
        folder = os.path.join(tmp, "ios", "CovenantWar")
        os.makedirs(folder)
        with open(os.path.join(tmp, "whole.pck"), "rb") as src, open(os.path.join(folder, "CovenantWar.pck"), "wb") as dst:
            dst.write(src.read())
        code, out = run(os.path.join(tmp, "ios"))
        expect("the pack inside the iPhone build's folder is found and passes", code == 0 and "can read them all" in out, out)

        junk = os.path.join(tmp, "junk.bin")
        with open(junk, "wb") as f:
            f.write(b"nothing of Godot's")
        code, out = run(junk)
        expect("something that isn't a pack is an error of its own", code == 2 and "couldn't read the pack" in out, out)

    print("BAKED SHADERS CHECK TEST: %s" % ("ok" if failed == 0 else "%d failed" % failed))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Reads the shaders baked into a build's pack and says whether the app will
be able to read every one of them.

    python3 tools/baked_shaders_check.py <pack.pck | app.zip | folder> [--list]

(21 December, Gary, from his Mac, the first baked .dmg: "Getting game ready
when you first load takes a long time then it just closed the app". Its
crash report was a FATAL in Godot's own shader code, and its log, just
before:

    ERROR: Not enough bytes for uniform in shader container.
    ERROR: Failed to parse shader container from binary.
    ERROR: Condition "shader.is_null()" is true. Returning: false
       at: _load_from_cache (servers/rendering/renderer_rd/shader_rd.cpp:680)
    ERROR: Parameter "shader" is null.          (twice)
    ERROR: FATAL: Index p_index = 19 is out of bounds (size() = 0).

What it was: when a shader needs more than the Mac or phone the bake is
aimed at can do (RenderingShaderContainerMetal::_set_code_from_spirv:
"Shader ... requires Apple6 / MSL 3.1 but target is ... Shader will be
compiled at runtime on the device"), Godot 4.7.2's baker writes an empty
placeholder for it, marked invalid, with nothing after each uniform. The app
reads every Metal shader as if that were there, so it runs off the end of a
placeholder and can't read it. Then the mend goes wrong too: the shaders of
that group read before the placeholder have been freed but are still on the
list, compiling them again in their place fails, the whole shader's list is
emptied while it's still marked good, and the next thing drawn with it asks
for an entry of an empty list: the app closes. One placeholder is enough.

So a pack with a placeholder in it must not go out. This reads every baked
shader file in the pack (.godot/shader_cache, Godot's "GDSC" files: a count,
then each variant's size and bytes) and each variant in it (a
RenderingShaderContainer: "GRSC"), and counts those that are placeholders
(no code inside, or Metal's invalid mark) and, for Metal's layout as of
Godot 4.7.2, those the app's own reading would run off the end of. With
--list every one found is named, otherwise the first dozen.

Exit 0: every baked shader can be read (or there are none). Exit 1: some
can't (the builds, tools/build_mac.sh and tools/build_ios.sh, then leave the
baked app off the release: the unbaked one stays). Exit 2: the pack itself
couldn't be read.)
"""
import os
import struct
import sys
import tempfile
import zipfile

CONTAINER_MAGIC = 0x43535247      # RenderingShaderContainer::CONTAINER_MAGIC_NUMBER, "GRSC"
METAL_FORMAT = 0x42424242         # RenderingShaderContainerMetal::_format()
METAL_INVALID = 0xFFFFFFFF        # HeaderData::INVALID_SHADER
# Sizes of Godot 4.7.2's structs (servers/rendering/rendering_shader_container.h,
# drivers/metal/rendering_shader_container_metal.h), container version 2,
# Metal format version 2. A later Godot with other versions gets the checks
# that don't depend on them, and says so.
CONTAINER_HEADER = 20             # magic, version, format, format version, shader count
REFLECTION = 64                   # ReflectionData (60, padded to its 8-byte member)
REFLECTION_SET_COUNT = 40         # where in it set_count is
REFLECTION_SPEC_COUNT = 12
REFLECTION_STAGE_COUNT = 52
REFLECTION_NAME_LEN = 56
METAL_HEADER = 36                 # HeaderData: the profile (20), MSL version, min OS, flags, push constant slot
METAL_FLAGS = 28                  # where in it flags is
BINDING = 20                      # ReflectionBindingData
METAL_UNIFORM = 60                # UniformData
SPECIALIZATION = 16               # ReflectionSpecializationData
SHADER_HEADER = 16                # ShaderHeader: stage, compressed size, flags, decompressed size
METAL_STAGE = 52                  # StageData


def pack_files(path):
    """(name, where its bytes start in the file, size) for each file of a Godot 4 .pck."""
    with open(path, "rb") as f:
        if f.read(4) != b"GDPC":
            raise ValueError("not a Godot pack")
        version, _maj, _min, _pat, flags, base = struct.unpack("<IIIIIQ", f.read(28))
        if version >= 3:
            dir_offset = struct.unpack("<Q", f.read(8))[0]
            f.seek(dir_offset)
        else:
            f.read(16 * 4)
        if flags & 1:
            raise ValueError("the pack's list of files is encrypted")
        out = []
        for _ in range(struct.unpack("<I", f.read(4))[0]):
            n = struct.unpack("<I", f.read(4))[0]
            name = f.read(n).rstrip(b"\0").decode()
            ofs, size = struct.unpack("<QQ", f.read(16))
            f.read(16)  # md5
            file_flags = struct.unpack("<I", f.read(4))[0]
            if file_flags & 3:
                continue  # encrypted, or a removal: nothing to read
            out.append((name, base + ofs, size))
        return out


def u32(data, at):
    return struct.unpack_from("<I", data, at)[0]


def check_container(data):
    """What's wrong with one baked shader variant: None if the app can read
    it, else (kind, why), kind "placeholder" or "unreadable". Also returns
    the shader's name when it can be told, and whether the full walk was
    done: (problem, name, walked)."""
    if len(data) < CONTAINER_HEADER:
        return ("unreadable", "too short to be a shader"), "", False
    magic, version, fmt, fmt_version, shader_count = struct.unpack_from("<5I", data, 0)
    if magic != CONTAINER_MAGIC:
        return ("unreadable", "not a shader container (no GRSC at its start)"), "", False
    known = fmt == METAL_FORMAT and version == 2 and fmt_version == 2
    if not known:
        if shader_count == 0:
            return ("placeholder", "no code inside"), "", False
        return None, "", False
    at = CONTAINER_HEADER
    if at + REFLECTION + METAL_HEADER > len(data):
        return ("unreadable", "runs out in its header"), "", True
    refl = at
    at += REFLECTION
    flags = u32(data, at + METAL_FLAGS)
    at += METAL_HEADER
    name_len = u32(data, refl + REFLECTION_NAME_LEN)
    name = ""
    if 0 < name_len <= 256 and at + name_len <= len(data):
        name = data[at:at + name_len].decode("utf-8", "replace")
    if flags == METAL_INVALID:
        return ("placeholder", "marked invalid by the baker (the shader needs more than the bake's target)"), name, True
    if shader_count == 0:
        return ("placeholder", "no code inside"), name, True
    # the app's own reading (RenderingShaderContainer::from_bytes), by sizes
    if at + name_len > len(data):
        return ("unreadable", "runs out in its name"), name, True
    at = (at + name_len + 3) & ~3
    for _ in range(u32(data, refl + REFLECTION_SET_COUNT)):
        if at + 4 > len(data):
            return ("unreadable", "runs out at a uniform set's count"), name, True
        count = u32(data, at)
        at += 4
        for _ in range(count):
            if at + BINDING > len(data):
                return ("unreadable", "runs out in its uniforms"), name, True
            at += BINDING + METAL_UNIFORM
    at += u32(data, refl + REFLECTION_SPEC_COUNT) * SPECIALIZATION
    at += u32(data, refl + REFLECTION_STAGE_COUNT) * 4
    if at > len(data):
        return ("unreadable", "runs out in its stages"), name, True
    for _ in range(shader_count):
        if at + SHADER_HEADER > len(data):
            return ("unreadable", "runs out at a stage's header"), name, True
        size = u32(data, at + 4)
        at += SHADER_HEADER
        if at + size > len(data):
            return ("unreadable", "runs out in a stage's code"), name, True
        at = ((at + size + 3) & ~3) + METAL_STAGE
    if at != len(data):
        return ("unreadable", "its size isn't what its parts add up to (%d against %d)" % (len(data), at)), name, True
    return None, name, True


def check_cache_file(data):
    """One baked shader file ("GDSC"): [(variant's place in the file, problem, name, walked)]."""
    if len(data) < 12 or data[:4] != b"GDSC":
        return None
    count = u32(data, 8)
    at = 12
    out = []
    for i in range(count):
        if at + 4 > len(data):
            out.append((i, ("unreadable", "the file ends before this variant"), "", False))
            break
        size = u32(data, at)
        at += 4
        if size == 0:
            continue  # not baked: the app makes it itself, cleanly
        if at + size > len(data):
            out.append((i, ("unreadable", "the file ends inside this variant"), "", False))
            break
        problem, name, walked = check_container(data[at:at + size])
        out.append((i, problem, name, walked))
        at += size
    return out


def is_baked(name):
    return ("shader_cache/" in name or "shader_baker/" in name) and name.endswith(".cache")


def check_pack(path):
    """Every baked shader in a .pck: (files, variants, walked, problems), problems
    a list of (file name, variant's place, kind, why, shader's name)."""
    files = variants = walked = 0
    problems = []
    with open(path, "rb") as f:
        for name, ofs, size in pack_files(path):
            if not is_baked(name):
                continue
            f.seek(ofs)
            found = check_cache_file(f.read(size))
            if found is None:
                problems.append((name, -1, "unreadable", "not a baked shader file (no GDSC at its start)", ""))
                files += 1
                continue
            files += 1
            for i, problem, shader, full in found:
                variants += 1
                walked += 1 if full else 0
                if problem is not None:
                    problems.append((name, i, problem[0], problem[1], shader))
    return files, variants, walked, problems


def find_pack(path, tmp):
    """The .pck at `path`: itself, the first in a folder, or the first in a
    zip (unpacked into `tmp`)."""
    if os.path.isdir(path):
        for root, _dirs, names in os.walk(path):
            for n in sorted(names):
                if n.endswith(".pck"):
                    return os.path.join(root, n)
        raise ValueError("no .pck under %s" % path)
    with open(path, "rb") as f:
        head = f.read(4)
    if head == b"GDPC":
        return path
    if head[:2] == b"PK":
        z = zipfile.ZipFile(path)
        names = [n for n in z.namelist() if n.endswith(".pck")]
        if not names:
            raise ValueError("no .pck in %s" % path)
        out = os.path.join(tmp, "app.pck")
        with z.open(names[0]) as src, open(out, "wb") as dst:
            while True:
                b = src.read(1 << 22)
                if not b:
                    break
                dst.write(b)
        return out
    raise ValueError("%s is neither a pack, a zip nor a folder" % path)


def main(argv):
    args = [a for a in argv[1:] if not a.startswith("--")]
    if len(args) != 1:
        print(__doc__)
        return 2
    show_all = "--list" in argv
    try:
        with tempfile.TemporaryDirectory() as tmp:
            files, variants, walked, problems = check_pack(find_pack(args[0], tmp))
    except (OSError, ValueError, struct.error, zipfile.BadZipFile) as e:
        print("baked_shaders_check: couldn't read the pack: %s" % e)
        return 2
    if files == 0:
        print("baked_shaders_check: no shaders are baked into this pack.")
        return 0
    how = "every one read through as the app reads it" if walked == variants else \
        "%d read through as the app reads it, the rest only looked at for code inside (another Godot's layout)" % walked
    print("baked_shaders_check: %d baked shader files, %d shaders in them, %s." % (files, variants, how))
    if not problems:
        print("baked_shaders_check: the app can read them all.")
        return 0
    placeholders = sum(1 for p in problems if p[2] == "placeholder")
    bad_files = len({p[0] for p in problems})
    print("baked_shaders_check: %d the app can't read (%d empty placeholders, %d damaged), in %d files. "
          "Godot 4.7.2 closes the app on the first of these it meets (tools/baked_shaders_check.py)."
          % (len(problems), placeholders, len(problems) - placeholders, bad_files))
    for name, i, kind, why, shader in (problems if show_all else problems[:12]):
        where = "variant %d of its group" % i if i >= 0 else "the file"
        print("  %s%s, %s: %s (%s)" % (shader + ", " if shader else "", where, kind, why, name))
    if not show_all and len(problems) > 12:
        print("  ... and %d more (--list for all)" % (len(problems) - 12))
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))

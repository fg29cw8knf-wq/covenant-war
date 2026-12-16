"""Sets one option of one export preset in export_presets.cfg.

    python3 tools/preset_option.py <preset name> <option> <value>

e.g. `tools/preset_option.py macOS shader_baker/enabled true`. The option is
changed in that preset's [preset.N.options] section only (added at the top of
it if it isn't there), so two presets with the same option don't get mixed
up: until 16 December tools/build_ios.sh changed the first
shader_baker/enabled line in the file, which was the iOS preset's only
because the macOS preset had none.
"""
import re
import sys


def set_option(text: str, preset: str, key: str, value: str) -> str:
    lines = text.split("\n")
    # which [preset.N] has this name
    number = None
    current = None
    for line in lines:
        m = re.match(r"^\[preset\.(\d+)\]$", line)
        if m:
            current = m.group(1)
        elif current is not None and line == 'name="%s"' % preset:
            number = current
            break
    if number is None:
        raise SystemExit("export_presets.cfg has no preset named %r" % preset)
    head = "[preset.%s.options]" % number
    if head not in lines:
        raise SystemExit("export_presets.cfg has no %s section" % head)
    start = lines.index(head) + 1
    end = start
    while end < len(lines) and not lines[end].startswith("["):
        end += 1
    for i in range(start, end):
        if lines[i].startswith(key + "="):
            lines[i] = "%s=%s" % (key, value)
            return "\n".join(lines)
    at = start
    while at < end and lines[at] == "":
        at += 1
    lines.insert(at, "%s=%s" % (key, value))
    return "\n".join(lines)


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit(__doc__)
    path = "export_presets.cfg"
    with open(path) as f:
        text = f.read()
    with open(path, "w") as f:
        f.write(set_option(text, sys.argv[1], sys.argv[2], sys.argv[3]))

#!/bin/sh
# Builds the Mac app (Apple silicon and Intel) into build/CovenantWar-Mac.zip:
# unzip it on a Mac and open "The Covenant War". It's signed ad hoc, not by a
# paid Apple developer account, so the first time macOS asks: System Settings >
# Privacy & Security > Open Anyway (docs/mac.md). Full quality, everything in one pack.
# Works on Linux or a Mac; needs Godot 4.7.2 with the macOS export template.
#
# (27 December) What comes out is a small app and the chapters it fetches, in
# build/game-files/ (tools/game_files.py): Godot exports the whole game in one
# pack as before, everything below is checked on that, and then it's split and
# the app signed again (tools/split_mac.sh). WHOLE_GAME=1 leaves it whole.
#
# The Mac's shaders baked in (16 December, Gary's Mac: "the game still keeps
# freezing and glitching"; his speed log had 781 shaders built on the first
# launch of a build, under the "Getting the game ready" bar and the title,
# with single frames of 22 seconds). As tools/build_ios.sh does for the
# phone: the macOS preset's shader baker (shader_baker/enabled) compiles the
# shaders into the app, which needs a real renderer running the export, the
# one the Mac uses (Forward+), and Apple's Metal compiler. So on a Mac the Mac
# workflow exports with GODOT_EXPORT_FLAGS="--rendering-method forward_plus"
# (a window, not --headless). Headless, or anywhere without the compiler,
# nothing is baked and the app is as before; if the windowed export fails, or
# Godot couldn't run Forward+ there (it would bake another renderer's
# shaders, of no use to the Mac), it's done headless. How many were baked is
# written to build/CovenantWar-Mac-baked.txt (0: none).
set -e
GODOT=${GODOT:-godot}
FLAGS=${GODOT_EXPORT_FLAGS:---headless}
. tools/build_info.sh
python3 tools/web_packs.py presets
rm -rf build/mac build/CovenantWar-Mac.zip && mkdir -p build/mac
cp export_presets.cfg build/export_presets.cfg.kept
trap 'python3 tools/game_files.py films-back; rm -f build_info.cfg; test -f build/export_presets.cfg.kept && mv build/export_presets.cfg.kept export_presets.cfg' EXIT
# (21 December) the Theora copies of the films this app carries whole stay
# out of its pack: they were never played, and kept the download over 2 GB
python3 tools/skip_theora.py macOS
test -n "$WHOLE_GAME" || python3 tools/game_files.py films-out
bake() {
	python3 tools/preset_option.py macOS shader_baker/enabled "$1"
}
if [ "$FLAGS" = "--headless" ]; then bake false; else bake true; fi
# baked_count: how many baked shaders the exported app's pack holds (0 if
# there's none): Godot puts them in the pack's shader cache folder, where the
# app looks for them
baked_count() {
	python3 - build/mac/CovenantWar.zip <<'PY' 2>/dev/null || echo 0
import os, sys, tempfile, zipfile
sys.path.insert(0, "tools")
import pck_list
try:
    z = zipfile.ZipFile(sys.argv[1])
except Exception:
    print(0); raise SystemExit
names = [n for n in z.namelist() if n.endswith(".pck")]
if not names:
    print(0); raise SystemExit
with tempfile.TemporaryDirectory() as d:
    p = os.path.join(d, "app.pck")
    with z.open(names[0]) as src, open(p, "wb") as dst:
        while True:
            b = src.read(1 << 22)
            if not b:
                break
            dst.write(b)
    print(sum(1 for n, s in pck_list.entries(p) if "shader_cache/" in n or "shader_baker/" in n))
PY
}
# export_watched: the export in a window, a line every two minutes on how far
# it has got; nothing new in its output for eight minutes and it's stopped
# and tried again, three times in all (Godot 4.7.2's baker sometimes stops
# dead part-way: tools/build_ios.sh, 11 December)
export_watched() {
	try=1
	while [ $try -le 3 ]; do
		rm -rf build/mac && mkdir -p build/mac
		start=$(date +%s)
		# shellcheck disable=SC2086
		"$GODOT" $FLAGS --export-release "macOS" build/mac/CovenantWar.zip > build/export-mac.log 2>&1 &
		pid=$!
		last=""
		still=0
		stuck=0
		while kill -0 "$pid" 2>/dev/null; do
			sleep 120
			kill -0 "$pid" 2>/dev/null || break
			now=$(tail -1 build/export-mac.log 2>/dev/null | cut -c1-160)
			if [ "$now" = "$last" ]; then still=$((still + 1)); else still=0; fi
			last=$now
			echo "[export, try $try, $(( ($(date +%s) - start) / 60 )) min] $(pgrep -f 'xcrun|metal' 2>/dev/null | wc -l | tr -d ' ') compiling; last line: $now"
			if [ $still -ge 4 ]; then
				echo "[export, try $try] nothing new for eight minutes: stopped."
				kill -9 "$pid" 2>/dev/null || true
				stuck=1
				break
			fi
		done
		status=0
		wait "$pid" || status=$?
		if [ $stuck = 0 ]; then
			break
		fi
		try=$((try + 1))
	done
	# (what Godot ran on: "Metal 4.0 - Forward+ - ..." is what's wanted)
	grep -a -m1 "Metal\|Vulkan\|OpenGL" build/export-mac.log || true
	grep -a "baking_shaders\|ERROR\|crashed" build/export-mac.log | tail -12
	if [ "$status" != 0 ] && test -s build/mac/CovenantWar.zip && [ "$(baked_count)" -gt 0 ]; then
		# (as on the phone: Godot 4.7.2 can crash as it closes after a baked
		# export; what it made is checked, not how it ended)
		echo "Godot crashed closing down (status $status) after the export: the app is complete, with $(baked_count) shaders baked in. Kept."
		status=0
	fi
	test "$status" = 0 || tail -60 build/export-mac.log
	if [ "$status" = 0 ] && ! grep -a -q "Forward+" build/export-mac.log; then
		echo "Godot didn't run Forward+ for the export (above): what it baked is no use to the Mac."
		return 1
	fi
	return $status
}
if [ "$FLAGS" = "--headless" ]; then
	"$GODOT" --headless --export-release "macOS" build/mac/CovenantWar.zip
elif ! export_watched || ! test -s build/mac/CovenantWar.zip; then
	echo "The export with the shader baker ($FLAGS) failed: exporting headless, nothing baked."
	rm -rf build/mac && mkdir -p build/mac
	bake false
	"$GODOT" --headless --export-release "macOS" build/mac/CovenantWar.zip
	echo 0 > build/CovenantWar-Mac-baked.txt
fi
test -s build/mac/CovenantWar.zip
if [ ! -f build/CovenantWar-Mac-baked.txt ]; then
	if [ "$FLAGS" = "--headless" ]; then echo 0; else baked_count; fi > build/CovenantWar-Mac-baked.txt
fi
echo "Shaders baked into the app: $(cat build/CovenantWar-Mac-baked.txt)"
# (21 December, Gary, the first baked .dmg on his Mac: "Getting game ready
# when you first load takes a long time then it just closed the app". Godot
# 4.7.2's baker had written 240 of the 3,670 baked shaders as empty
# placeholders (they use image atomics, which want MSL 3.1, macOS 14, and
# the bake was aimed at the preset's default, macOS 13), and the app can't
# read a placeholder and closes on the first it meets: every scene shader's
# "advanced" group had two, and the rooms' baked light turns that group on.
# The macOS preset now says application/min_macos_version_arm64="14.00", so
# none are written; and every baked shader is read here as the app reads it.
# One it couldn't read, and this stops: the baked app goes nowhere, and the
# unbaked one stays on the release. tools/baked_shaders_check.py has the rest.)
if [ "$(cat build/CovenantWar-Mac-baked.txt)" -gt 0 ] && ! python3 tools/baked_shaders_check.py build/mac/CovenantWar.zip; then
	echo "::error::The baked Mac app has shaders in it that the app can't read (above): Godot 4.7.2 closes the app on them. The baked app isn't kept; the unbaked one stays on the release."
	exit 1
fi
# (21 December) the pictures: the macOS preset exports the BPTC/S3TC set
# alone now (every Mac reads that one; the ASTC/ETC2 copies doubled the
# download and were never read): how many of each, and a warning if one of
# the set is missing
python3 tools/pack_formats.py build/mac/CovenantWar.zip bptc macOS \
	|| echo "::warning::Pictures missing from the Mac app's pack (above)"
test -n "$WHOLE_GAME" || tools/split_mac.sh build/mac/CovenantWar.zip
mv build/mac/CovenantWar.zip build/CovenantWar-Mac.zip
echo "$BUILD_PUBLISHED" > build/CovenantWar-Mac.txt
ls -l build/CovenantWar-Mac.zip
echo "Built build/CovenantWar-Mac.zip ($BUILD_PUBLISHED)."

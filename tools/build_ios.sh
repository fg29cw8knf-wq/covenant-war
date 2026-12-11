#!/bin/sh
# Builds the iPhone/iPad app as an Xcode project, zipped into
# build/CovenantWar-iOS.zip: unzip it on a Mac, open CovenantWar.xcodeproj,
# pick your Apple ID as the team and press Run (the steps are in docs/iphone.md).
# Works on Linux or a Mac; needs Godot 4.7.2 with the iOS export templates.
# Everything is in one pack at full quality.
#
# The phone's shaders baked in (11 December, Gary's yes): the iOS preset has
# Godot's shader baker on (shader_baker/enabled), which compiles the shaders
# the app needs into it, so the phone doesn't build them the first time each
# thing is drawn (his speed log: tens of seconds on a build's first launch).
# It only works with a real renderer running the export, the one the phone
# uses (Mobile), and Apple's Metal compiler, so on a Mac the iPhone workflow
# exports with GODOT_EXPORT_FLAGS="--rendering-method mobile" (a window, not
# --headless). Headless, or anywhere without the compiler, nothing is baked
# and the app is as before; if the windowed export fails it's done headless.
# How many were baked is written to build/CovenantWar-iOS-baked.txt.
set -e
GODOT=${GODOT:-godot}
FLAGS=${GODOT_EXPORT_FLAGS:---headless}
. tools/build_info.sh
python3 tools/web_packs.py presets
rm -rf build/ios build/CovenantWar-iOS.zip && mkdir -p build/ios
# bake: true/false, the iOS preset's shader_baker/enabled for this export (off
# headless, where nothing could be baked: the app exactly as before)
bake() {
	python3 - "$1" <<'PY'
import re, sys
t = open("export_presets.cfg").read()
t2 = re.sub(r"^shader_baker/enabled=(true|false)$", "shader_baker/enabled=" + sys.argv[1], t, count=1, flags=re.M)
open("export_presets.cfg", "w").write(t2)
PY
}
cp export_presets.cfg build/export_presets.cfg.kept
trap 'rm -f build_info.cfg; test -f build/export_presets.cfg.kept && mv build/export_presets.cfg.kept export_presets.cfg' EXIT
if [ "$FLAGS" = "--headless" ]; then bake false; else bake true; fi
# shellcheck disable=SC2086
if ! "$GODOT" $FLAGS --export-release "iOS" build/ios/CovenantWar.ipa || ! test -d build/ios/CovenantWar.xcodeproj; then
	test "$FLAGS" != "--headless" || exit 1
	echo "The export with the shader baker ($FLAGS) failed: exporting headless, nothing baked."
	rm -rf build/ios && mkdir -p build/ios
	bake false
	"$GODOT" --headless --export-release "iOS" build/ios/CovenantWar.ipa
fi
test -d build/ios/CovenantWar.xcodeproj
pck=$(find build/ios -name '*.pck' | head -1)
baked=0
if [ -n "$pck" ]; then
	baked=$(python3 -c "import sys; sys.path.insert(0, 'tools'); import pck_list; print(sum(1 for n, s in pck_list.entries(sys.argv[1]) if '/shader_baker/' in n))" "$pck")
fi
echo "$baked" > build/CovenantWar-iOS-baked.txt
echo "Shaders baked into the app: $baked"
# Godot needs a team ID (CHOOSETEAM in export_presets.cfg); it is blanked here so
# Xcode asks for one: your Apple ID's Personal Team.
python3 tools/ios_tidy.py build/ios
(cd build && mv ios CovenantWar && zip -qr -y CovenantWar-iOS.zip CovenantWar && mv CovenantWar ios)
echo "$BUILD_PUBLISHED" > build/CovenantWar-iOS.txt
ls -l build/CovenantWar-iOS.zip
echo "Built build/CovenantWar-iOS.zip ($BUILD_PUBLISHED)."

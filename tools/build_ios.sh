#!/bin/sh
# Builds the iPhone/iPad app as an Xcode project, zipped into
# build/CovenantWar-iOS.zip: unzip it on a Mac, open CovenantWar.xcodeproj,
# pick your Apple ID as the team and press Run (the steps are in docs/iphone.md).
# Works on Linux or a Mac; needs Godot 4.7.2 with the iOS export templates.
# Everything is at full quality. (27 December) What comes out is a small app
# and the chapters it fetches, in build/game-files/ (tools/game_files.py):
# Godot exports the whole game in one pack as before, that's what's checked,
# and then it's split. WHOLE_GAME=1 leaves it whole.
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
# headless, where nothing could be baked: the app exactly as before). Only the
# iOS preset's: the macOS preset has its own since 16 December.
bake() {
	python3 tools/preset_option.py iOS shader_baker/enabled "$1"
}
cp export_presets.cfg build/export_presets.cfg.kept
trap 'python3 tools/game_files.py films-back; rm -f build_info.cfg; test -f build/export_presets.cfg.kept && mv build/export_presets.cfg.kept export_presets.cfg' EXIT
# (21 December) the Theora copies of the films this app carries whole stay
# out of its pack: they were never played, and kept the download over 2 GB
python3 tools/skip_theora.py iOS
test -n "$WHOLE_GAME" || python3 tools/game_files.py films-out
if [ "$FLAGS" = "--headless" ]; then bake false; else bake true; fi
# export: the export, with (not headless) a line every two minutes on how far
# it has got, and Godot's own output at the end. Not headless it's watched:
# Godot 4.7.2's baker sometimes stops dead part-way (twice of three runs on 11
# December, both at the same file, characters/clips/shared.glb, nothing moving
# for ninety minutes; the third went straight past it and baked in ten), so an
# export with nothing new in its output for eight minutes is stopped and tried
# again, three times in all.
export_ios() {
	if [ "$FLAGS" = "--headless" ]; then
		"$GODOT" --headless --export-release "iOS" build/ios/CovenantWar.ipa
		return
	fi
	try=1
	while [ $try -le 3 ]; do
		rm -rf build/ios && mkdir -p build/ios
		start=$(date +%s)
		# shellcheck disable=SC2086
		"$GODOT" $FLAGS --export-release "iOS" build/ios/CovenantWar.ipa > build/export.log 2>&1 &
		pid=$!
		last=""
		still=0
		stuck=0
		while kill -0 "$pid" 2>/dev/null; do
			sleep 120
			kill -0 "$pid" 2>/dev/null || break
			now=$(tail -1 build/export.log 2>/dev/null | cut -c1-160)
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
	grep -a "baking_shaders\|ERROR\|crashed" build/export.log | tail -12
	if [ "$status" != 0 ] && test -d build/ios/CovenantWar.xcodeproj && [ "$(baked_count)" -gt 0 ]; then
		# (11 December: Godot 4.7.2 crashes as it closes after a baked export,
		# in its shutdown, the export done; what it made is checked, not how
		# it ended)
		echo "Godot crashed closing down (status $status) after the export: the app is complete, with $(baked_count) shaders baked in. Kept."
		status=0
	fi
	test "$status" = 0 || tail -60 build/export.log
	return $status
}
# baked_count: how many baked shaders the exported pack holds (0 if there's no
# pack, or it isn't whole): Godot puts them in the pack's shader cache folder,
# .godot/shader_cache, where the app looks for them
baked_count() {
	pck=$(find build/ios -name '*.pck' 2>/dev/null | head -1)
	if [ -z "$pck" ]; then
		echo 0
		return
	fi
	python3 -c "import sys; sys.path.insert(0, 'tools'); import pck_list; print(sum(1 for n, s in pck_list.entries(sys.argv[1]) if 'shader_cache/' in n or 'shader_baker/' in n))" "$pck" 2>/dev/null || echo 0
}
if ! export_ios || ! test -d build/ios/CovenantWar.xcodeproj; then
	test "$FLAGS" != "--headless" || exit 1
	echo "The export with the shader baker ($FLAGS) failed: exporting headless, nothing baked."
	rm -rf build/ios && mkdir -p build/ios
	bake false
	"$GODOT" --headless --export-release "iOS" build/ios/CovenantWar.ipa
fi
test -d build/ios/CovenantWar.xcodeproj
baked=$(baked_count)
echo "$baked" > build/CovenantWar-iOS-baked.txt
echo "Shaders baked into the app: $baked"
# (21 December: the baked Mac app closed on Gary's Mac, on empty placeholders
# Godot 4.7.2's baker writes for shaders that need more than the bake is aimed
# at, which the app can't read: tools/build_mac.sh, tools/baked_shaders_check.py.
# The phone's bake of that day had none, all 2,619 of its shaders read
# through; this keeps it so. One the app couldn't read, and this stops: the
# baked app goes nowhere, and the unbaked one stays on the release.)
if [ "$baked" -gt 0 ] && ! python3 tools/baked_shaders_check.py build/ios; then
	echo "::error::The baked iPhone app has shaders in it that the app can't read (above): Godot 4.7.2 closes the app on them. The baked app isn't kept; the unbaked one stays on the release."
	exit 1
fi
# Godot needs a team ID (CHOOSETEAM in export_presets.cfg); it is blanked here so
# Xcode asks for one: your Apple ID's Personal Team.
python3 tools/ios_tidy.py build/ios
if [ -z "$WHOLE_GAME" ]; then
	pck=$(find build/ios -name '*.pck' | head -1)
	python3 tools/game_files.py split "$pck" ios
	python3 tools/game_files.py check build/ios-contents.txt "$pck" build/game-files
fi
(cd build && mv ios CovenantWar && zip -qr -y CovenantWar-iOS.zip CovenantWar && mv CovenantWar ios)
echo "$BUILD_PUBLISHED" > build/CovenantWar-iOS.txt
ls -l build/CovenantWar-iOS.zip
echo "Built build/CovenantWar-iOS.zip ($BUILD_PUBLISHED)."

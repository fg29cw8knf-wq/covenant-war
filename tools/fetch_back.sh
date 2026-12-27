#!/bin/sh
# The last check before an app is published: it fetches its chapters from
# GitHub itself, as it will on Gary's Mac or phone, and reads every file of
# the export back against its sum (--check-files). On a Mac that's the signed
# Mac app; anywhere else, and for the iPhone's, its pack in Godot. Run after
# tools/publish_game_files.py. Anything missing or different, and it fails.
#   tools/fetch_back.sh mac|ios
set -e
what=$1
here=$PWD
back=$here/build/fetch-back
rm -rf "$back" && mkdir -p "$back/empty"
if [ "$what" = "mac" ] && command -v ditto >/dev/null 2>&1; then
	ditto -x -k build/CovenantWar-Mac.zip "$back/app"
	app=$(find "$back/app" -maxdepth 1 -name '*.app' | head -1)
	set -- "$app/Contents/MacOS/$(basename "$app" .app)" --headless
elif [ "$what" = "mac" ]; then
	unzip -q build/CovenantWar-Mac.zip '*.pck' -d "$back/app"
	set -- godot --headless --main-pack "$(find "$back/app" -name '*.pck' | head -1)"
else
	set -- godot --headless --main-pack "$here/$(find build/ios -name '*.pck' | head -1)"
fi
cd "$back/empty"
status=0
perl -e 'alarm 1500; exec @ARGV' "$@" -- --files-in="$back/files" --check-files="$here/build/$what-contents.txt" > "$back/log.txt" 2>&1 || status=$?
grep "GameFiles" "$back/log.txt" | tail -12 || true
if ! grep -q "GameFiles: .* 0 missing or different" "$back/log.txt"; then
	tail -40 "$back/log.txt"
	echo "::error::The app couldn't get the whole game back from GitHub (status $status): it isn't published."
	exit 1
fi
cd "$here"
rm -rf "$back"

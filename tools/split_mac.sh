#!/bin/sh
# Splits the Mac app into a small app and the chapters it fetches
# (tools/game_files.py: build/game-files/), and signs the app again: its
# signature covers the pack, which has just changed. Signed as Godot signs it
# (ad hoc, the hardened runtime, com.covenantwar.game, and leave to load the
# film player's library): Apple's codesign on a Mac, rcodesign (fetched) on
# Linux. On a Mac the app is then run, with no window, against the pieces on
# this machine: it fetches them all, loads them, and reads every file of the
# export back against its sum (--check-files). Any of it wrong, and this fails.
#   tools/split_mac.sh <the exported zip>
set -e
zip=$1
work=build/split-mac
rm -rf "$work" && mkdir -p "$work"
if command -v ditto >/dev/null 2>&1; then ditto -x -k "$zip" "$work"; else unzip -q "$zip" -d "$work"; fi
app=$(find "$work" -maxdepth 1 -name '*.app' | head -1)
pck=$(find "$app/Contents/Resources" -name '*.pck' | head -1)
python3 tools/game_files.py split "$pck" mac
python3 tools/game_files.py check build/mac-contents.txt "$pck" build/game-files
cat > "$work/app.entitlements" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>com.apple.security.cs.disable-library-validation</key>
	<true/>
</dict>
</plist>
PLIST
rm -f "$zip"
if command -v codesign >/dev/null 2>&1; then
	codesign --force --sign - --options runtime --identifier com.covenantwar.game --entitlements "$work/app.entitlements" "$app"
	codesign --verify --deep --strict --verbose=2 "$app"
	python3 -m http.server 8099 --bind 127.0.0.1 --directory build/game-files > /dev/null 2>&1 &
	server=$!
	log=build/split-mac-check.log
	status=0
	perl -e 'alarm 900; exec @ARGV' "$app/Contents/MacOS/$(basename "$app" .app)" --headless -- --files-from=http://127.0.0.1:8099/ \
		--files-in="$PWD/$work/fetched" --check-files="$PWD/build/mac-contents.txt" > "$log" 2>&1 || status=$?
	kill $server 2>/dev/null || true
	grep "GameFiles" "$log" || true
	if ! grep -q "GameFiles: .* 0 missing or different" "$log"; then
		tail -40 "$log"
		echo "::error::The split Mac app didn't get the whole game back from its chapters (status $status)."
		exit 1
	fi
	(cd "$work" && ditto -c -k --keepParent "$(basename "$app")" ../split-mac.zip)
else
	sign=$(command -v rcodesign || true)
	if [ -z "$sign" ]; then
		ver=0.29.0
		mkdir -p build/rcodesign
		curl -fsSL --retry 3 "https://github.com/indygreg/apple-platform-rs/releases/download/apple-codesign%2F$ver/apple-codesign-$ver-x86_64-unknown-linux-musl.tar.gz" \
			| tar xz -C build/rcodesign --strip-components=1
		sign=build/rcodesign/rcodesign
	fi
	"$sign" sign --entitlements-xml-path "$work/app.entitlements" "$app" 2>&1 | tail -2
	(cd "$work" && zip -qr -y ../split-mac.zip "$(basename "$app")")
fi
mv build/split-mac.zip "$zip"
rm -rf "$work"
ls -l "$zip"

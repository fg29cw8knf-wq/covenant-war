#!/bin/sh
# Turns the Mac app's zip (tools/build_mac.sh) into a disk image,
# build/CovenantWar-Mac.dmg: open it, drag The Covenant War onto the
# Applications folder beside it, and open it from there (docs/mac.md).
# (21 December, Gary: "how do i get the baked version" and his yes to a .dmg:
# with its shaders baked in the zip came to 2.27 GB, over GitHub's 2 GB limit
# for a release file, so the Mac release only ever carried the unbaked build.
# A disk image compressed with LZMA (ULMO) packs the app tighter than the
# zip's deflate.) On a Mac only (hdiutil). Prints the size; exit 1 if it
# couldn't make one.
#   tools/make_dmg.sh [zip] [dmg]
set -e
zip=${1:-build/CovenantWar-Mac.zip}
dmg=${2:-build/CovenantWar-Mac.dmg}
stage=build/dmg
rm -rf "$stage" "$dmg"
mkdir -p "$stage"
# (ditto keeps the app's permissions, links and signature as they were zipped)
ditto -x -k "$zip" "$stage"
ln -s /Applications "$stage/Applications"
ls -la "$stage"
hdiutil create -volname "The Covenant War" -srcfolder "$stage" -fs HFS+ -format ULMO -ov "$dmg"
rm -rf "$stage"
test -s "$dmg"
ls -l "$dmg" "$zip"
echo "make_dmg: $dmg is $(wc -c < "$dmg" | tr -d ' ') bytes (the zip $(wc -c < "$zip" | tr -d ' '))."

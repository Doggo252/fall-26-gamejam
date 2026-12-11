#!/bin/bash
# Builds "Builds/Mac/Dungeons n' Puzzles v1.0.dmg" from the Mac build, with the game icon as the disk's icon
# and an Applications shortcut to drag the game onto. Needs macOS (hdiutil). Run from the repo root: bash Tools/BuildDmg.sh
set -euo pipefail
name="Dungeons n' Puzzles"
version=1.0
app="Builds/Mac/$name.app"
dmg="Builds/Mac/$name v$version.dmg"

work=$(mktemp -d)
trap 'hdiutil detach "$work/mnt" -quiet 2>/dev/null || true; rm -rf "$work"' EXIT

mkdir "$work/stage" "$work/mnt"
cp -R "$app" "$work/stage/"
ln -s /Applications "$work/stage/Applications"
cp "$app/Contents/Resources/PlayerIcon.icns" "$work/stage/.VolumeIcon.icns" # the game icon Unity put in the app

# A writable image first, so the volume can be flagged as having a custom icon, then compressed.
hdiutil create -volname "$name" -srcfolder "$work/stage" -fs HFS+ -format UDRW -ov "$work/rw.dmg"
hdiutil attach "$work/rw.dmg" -mountpoint "$work/mnt" -nobrowse -noautoopen -quiet
# Finder info of the volume root: byte 8 = 0x04 is kHasCustomIcon, which tells Finder to use .VolumeIcon.icns.
xattr -wx com.apple.FinderInfo 0000000000000000040000000000000000000000000000000000000000000000 "$work/mnt"
hdiutil detach "$work/mnt" -quiet
hdiutil convert "$work/rw.dmg" -format UDZO -ov -o "$dmg"
echo "Built $dmg"

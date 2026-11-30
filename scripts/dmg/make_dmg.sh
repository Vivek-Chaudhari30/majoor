#!/bin/bash
# Package Majoor.app into a styled DMG: custom background (design/dmg/
# background.tiff), 128pt icons laid out app → Applications, and the app icon
# as the volume icon.
#
#   scripts/dmg/make_dmg.sh path/to/Majoor.app dist/Majoor-vX.Y.Z.dmg
#
# Uses Finder via AppleScript to store the window layout in the image, so the
# first run asks for permission to control Finder.
# Redraw the art with: python3 -I scripts/dmg/make_background.py
set -euo pipefail

APP="${1:?usage: make_dmg.sh Majoor.app out.dmg}"
OUT="${2:?usage: make_dmg.sh Majoor.app out.dmg}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
BG="$ROOT/design/dmg/background.tiff"
VOLNAME="Majoor"

WORK="$(mktemp -d)"
trap 'hdiutil detach -quiet "$MNT" 2>/dev/null || true; rm -rf "$WORK"' EXIT
MNT=""

STAGE="$WORK/stage"
mkdir -p "$STAGE/.background"
ditto "$APP" "$STAGE/Majoor.app"
ln -s /Applications "$STAGE/Applications"
cp "$BG" "$STAGE/.background/background.tiff"

RW="$WORK/rw.dmg"
hdiutil create -quiet -volname "$VOLNAME" -srcfolder "$STAGE" -fs HFS+ \
  -format UDRW -size 80m "$RW"
MNT="$(hdiutil attach -readwrite -noverify -noautoopen "$RW" | awk -F'\t' '/\/Volumes\//{print $NF}')"
DISK="$(basename "$MNT")"

# Volume icon = app icon.
ICNS="$APP/Contents/Resources/AppIcon.icns"
if [[ -f "$ICNS" ]]; then
  cp "$ICNS" "$MNT/.VolumeIcon.icns"
  SetFile -c icnC "$MNT/.VolumeIcon.icns"
  SetFile -a C "$MNT"
fi

# Window: 640x400 content (+28 title bar), icon positions match the art.
osascript <<EOF
tell application "Finder"
  tell disk "$DISK"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set pathbar visible of container window to false
    set sidebar width of container window to 0
    set the bounds of container window to {200, 120, 840, 548}
    set opts to the icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 128
    set text size of opts to 13
    set background picture of opts to file ".background:background.tiff"
    set position of item "Majoor.app" of container window to {170, 190}
    set position of item "Applications" of container window to {470, 190}
    close
    open
    set the bounds of container window to {200, 120, 840, 548}
    update without registering applications
    delay 2
    close
  end tell
end tell
EOF

# Give Finder time to write .DS_Store before detaching.
sleep 2
rm -rf "$MNT/.fseventsd"
sync
hdiutil detach -quiet "$MNT"
MNT=""
rm -f "$OUT"
hdiutil convert -quiet "$RW" -format UDZO -imagekey zlib-level=9 -o "$OUT"
echo "$OUT"

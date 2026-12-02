#!/bin/bash
# Build, package and (optionally) publish a Majoor release with a signed
# Sparkle update feed.
#
#   scripts/release.sh NOTES.md                 # build + package into dist/
#   scripts/release.sh NOTES.md --publish "Title"   # …and create the GitHub release
#
# Before running: bump MARKETING_VERSION *and* CURRENT_PROJECT_VERSION in
# project.yml. Sparkle compares CURRENT_PROJECT_VERSION (CFBundleVersion), so
# it must go up every release or nobody gets the update.
#
# Signing: uses the EdDSA private key stored in the login Keychain under the
# account "majoor" (created once with `generate_keys --account majoor`). Its
# public half is SUPublicEDKey in Majoor/Info.plist. Lose the key = existing
# installs can't verify new updates, so back it up:
#   <sparkle bin>/generate_keys --account majoor -x majoor-sparkle-key.txt
#
# Output (dist/):
#   Majoor-vX.Y.Z.dmg   – manual download (website button), styled by scripts/dmg/
#   Majoor-vX.Y.Z.zip   – the archive Sparkle installs
#   appcast.xml         – update feed; attached to the release so
#                         releases/latest/download/appcast.xml (SUFeedURL) finds it
set -euo pipefail
cd "$(dirname "$0")/.."

NOTES="${1:?usage: scripts/release.sh NOTES.md [--publish \"Title\"]}"
PUBLISH="${2:-}"
TITLE="${3:-}"
REPO="Vivek-Chaudhari30/my_majoor"

VERSION=$(sed -nE 's/^ *MARKETING_VERSION: *"([^"]+)".*/\1/p' project.yml)
BUILD=$(sed -nE 's/^ *CURRENT_PROJECT_VERSION: *"([^"]+)".*/\1/p' project.yml)
TAG="v$VERSION"
echo "==> Majoor $TAG (build $BUILD)"

if gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
  echo "Release $TAG already exists. Bump the version in project.yml first." >&2
  exit 1
fi

echo "==> Building universal Release"
xcodegen >/dev/null
xcodebuild -project Majoor.xcodeproj -scheme Majoor -configuration Release \
  -derivedDataPath build/release ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO \
  build -quiet
APP=build/release/Build/Products/Release/Majoor.app
SPARKLE_BIN=build/release/SourcePackages/artifacts/sparkle/Sparkle/bin
lipo -archs "$APP/Contents/MacOS/Majoor"

echo "==> Packaging"
mkdir -p dist
rm -f "dist/Majoor-$TAG.dmg" "dist/Majoor-$TAG.zip" dist/appcast.xml
scripts/dmg/make_dmg.sh "$APP" "dist/Majoor-$TAG.dmg" >/dev/null
ditto -c -k --keepParent "$APP" "dist/Majoor-$TAG.zip"

echo "==> Signing update and generating appcast"
UPDATES="build/updates/$TAG"
rm -rf "$UPDATES" && mkdir -p "$UPDATES"
cp "dist/Majoor-$TAG.zip" "$UPDATES/"
cp "$NOTES" "$UPDATES/Majoor-$TAG.md"
"$SPARKLE_BIN/generate_appcast" --account majoor \
  --download-url-prefix "https://github.com/$REPO/releases/download/$TAG/" \
  --link "https://majoor.vercel.app" \
  --embed-release-notes \
  "$UPDATES"
cp "$UPDATES/appcast.xml" dist/appcast.xml

(cd dist && shasum -a 256 "Majoor-$TAG.dmg" "Majoor-$TAG.zip")

# The GitHub release page always ends with the first-time install steps
# (scripts/release-install.md, screenshots served from the site's
# public/install/). Sparkle's in-app notes above stay without them: people
# who see those already have Majoor installed.
GH_NOTES="build/updates/$TAG/release-notes-github.md"
{ cat "$NOTES"; echo; cat scripts/release-install.md; } > "$GH_NOTES"

if [[ "$PUBLISH" == "--publish" ]]; then
  echo "==> Publishing GitHub release $TAG"
  gh release create "$TAG" "dist/Majoor-$TAG.dmg" "dist/Majoor-$TAG.zip" dist/appcast.xml \
    --repo "$REPO" --target "$(git rev-parse HEAD)" \
    --title "${TITLE:-$TAG}" --notes-file "$GH_NOTES" --latest
else
  echo "==> Built. Re-run with --publish \"Title\" to create the GitHub release."
fi

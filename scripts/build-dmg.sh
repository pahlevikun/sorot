#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEME="Sorot"
VERSION="1.0.0"
BUILD_DIR="$ROOT/build"
ARCHIVE="$BUILD_DIR/Sorot.xcarchive"
STAGE="$BUILD_DIR/dmg-stage"
DMG="$BUILD_DIR/Sorot-${VERSION}.dmg"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "error: Sorot DMG packaging requires macOS and Xcode" >&2
  exit 1
fi

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR" "$STAGE"

cd "$ROOT/Sorot"

xcodebuild \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination 'generic/platform=macOS' \
  -archivePath "$ARCHIVE" \
  archive

APP="$ARCHIVE/Products/Applications/Sorot.app"
if [[ ! -d "$APP" ]]; then
  echo "error: archive did not produce Sorot.app at $APP" >&2
  exit 1
fi

cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"

hdiutil create \
  -volname "Sorot" \
  -srcfolder "$STAGE" \
  -ov \
  -format UDZO \
  "$DMG"

echo "DMG: $DMG"
shasum -a 256 "$DMG"

#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
ICON_TMP="$BUILD_DIR/icon_tmp"
ICONSET="$ICON_TMP/AppIcon.iconset"
SDK_PATH="$(xcrun --show-sdk-path)"
SVG_SOURCE="$PROJECT_DIR/icon/Dial.svg"

echo "═══════════════════════════════════════════════"
echo "  Building Dial App Icon"
echo "═══════════════════════════════════════════════"

rm -rf "$ICON_TMP"
mkdir -p "$ICONSET"

echo ""
echo "→ Step 1: Compiling SVG rasterizer..."
swiftc \
  -sdk "$SDK_PATH" \
  -target arm64-apple-macos13.0 \
  -O \
  -o "$ICON_TMP/generate-icon" \
  "$PROJECT_DIR/icon/main.swift"

# Each iconset entry, rendered natively from the vector at its exact pixel
# size rather than downsampled from one master — keeps the fine pixel-art
# details in the artwork crisp at small sizes.
echo ""
echo "→ Step 2: Rendering each size from the vector source..."
render() {
  "$ICON_TMP/generate-icon" "$SVG_SOURCE" "$1" "$ICONSET/$2"
}
render 16   icon_16x16.png
render 32   icon_16x16@2x.png
render 32   icon_32x32.png
render 64   icon_32x32@2x.png
render 128  icon_128x128.png
render 256  icon_128x128@2x.png
render 256  icon_256x256.png
render 512  icon_256x256@2x.png
render 512  icon_512x512.png
render 1024 icon_512x512@2x.png

echo ""
echo "→ Step 3: Packing .icns..."
mkdir -p "$PROJECT_DIR/icon"
iconutil -c icns "$ICONSET" -o "$PROJECT_DIR/icon/AppIcon.icns"

rm -rf "$ICON_TMP"

echo ""
echo "═══════════════════════════════════════════════"
echo "  ✓ Icon built!"
echo "  Output: $PROJECT_DIR/icon/AppIcon.icns"
echo "═══════════════════════════════════════════════"

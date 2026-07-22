#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
ICON_TMP="$BUILD_DIR/icon_tmp"
ICONSET="$ICON_TMP/AppIcon.iconset"
SDK_PATH="$(xcrun --show-sdk-path)"

echo "═══════════════════════════════════════════════"
echo "  Building Dial App Icon"
echo "═══════════════════════════════════════════════"

rm -rf "$ICON_TMP"
mkdir -p "$ICONSET"

echo ""
echo "→ Step 1: Compiling icon generator..."
swiftc \
  -sdk "$SDK_PATH" \
  -target arm64-apple-macos13.0 \
  -O \
  -o "$ICON_TMP/generate-icon" \
  "$PROJECT_DIR/BauhausClock/Palettes.swift" \
  "$PROJECT_DIR/BauhausClock/ClockRenderer.swift" \
  "$PROJECT_DIR/icon/main.swift"

echo ""
echo "→ Step 2: Rendering 1024x1024 master..."
"$ICON_TMP/generate-icon" "$ICON_TMP/icon_1024.png"

echo ""
echo "→ Step 3: Generating iconset sizes..."
sips -z 16 16   "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_16x16.png"      >/dev/null
sips -z 32 32   "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_16x16@2x.png"   >/dev/null
sips -z 32 32   "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_32x32.png"      >/dev/null
sips -z 64 64   "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_32x32@2x.png"   >/dev/null
sips -z 128 128 "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_128x128.png"    >/dev/null
sips -z 256 256 "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_128x128@2x.png" >/dev/null
sips -z 256 256 "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_256x256.png"    >/dev/null
sips -z 512 512 "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_256x256@2x.png" >/dev/null
sips -z 512 512 "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_512x512.png"    >/dev/null
cp "$ICON_TMP/icon_1024.png" "$ICONSET/icon_512x512@2x.png"

echo ""
echo "→ Step 4: Packing .icns..."
mkdir -p "$PROJECT_DIR/icon"
iconutil -c icns "$ICONSET" -o "$PROJECT_DIR/icon/AppIcon.icns"

rm -rf "$ICON_TMP"

echo ""
echo "═══════════════════════════════════════════════"
echo "  ✓ Icon built!"
echo "  Output: $PROJECT_DIR/icon/AppIcon.icns"
echo "═══════════════════════════════════════════════"

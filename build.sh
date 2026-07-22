#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
SAVER_NAME="Dial"
SAVER_PATH="$BUILD_DIR/$SAVER_NAME.saver"
SDK_PATH="$(xcrun --show-sdk-path)"

echo "═══════════════════════════════════════════════"
echo "  Building Bauhaus Clock Screensaver (Native)"
echo "═══════════════════════════════════════════════"

# ── Step 1: Create .saver bundle structure ──
echo ""
echo "→ Step 1: Assembling .saver bundle..."
rm -rf "$SAVER_PATH"
mkdir -p "$SAVER_PATH/Contents/MacOS"
mkdir -p "$SAVER_PATH/Contents/Resources"

# Copy Info.plist
cp "$PROJECT_DIR/BauhausClock/Info.plist" "$SAVER_PATH/Contents/Info.plist"
cp "$PROJECT_DIR/icon/AppIcon.icns" "$SAVER_PATH/Contents/Resources/AppIcon.icns"

# ── Step 2: Compile Swift → bundle binary ──
echo ""
echo "→ Step 2: Compiling Swift..."

SWIFT_FILES=(
  "$PROJECT_DIR/BauhausClock/Palettes.swift"
  "$PROJECT_DIR/BauhausClock/ClockRenderer.swift"
  "$PROJECT_DIR/BauhausClock/ClockScreenSaverView.swift"
)

swiftc \
  -sdk "$SDK_PATH" \
  -target arm64-apple-macos13.0 \
  -emit-library \
  -module-name "$SAVER_NAME" \
  -o "$SAVER_PATH/Contents/MacOS/$SAVER_NAME" \
  -Xlinker -bundle \
  -Xlinker -rpath -Xlinker @loader_path/Frameworks \
  -framework ScreenSaver \
  -framework AppKit \
  -framework CoreText \
  -O \
  "${SWIFT_FILES[@]}"

# Verify binary type
FILE_TYPE=$(file "$SAVER_PATH/Contents/MacOS/$SAVER_NAME")
echo "  $FILE_TYPE"

# ── Step 3: Code sign the bundle ──
# (retried: on iCloud-synced project folders, com.apple.FinderInfo can be
# re-applied by the File Provider daemon mid-build and trip up codesign)
echo ""
echo "→ Step 3: Code signing..."
for attempt in 1 2 3 4 5; do
  xattr -cr "$SAVER_PATH"
  if codesign --force --deep --sign - "$SAVER_PATH" 2>/tmp/dial-codesign-err.txt; then
    break
  fi
  if [ "$attempt" -eq 5 ]; then
    cat /tmp/dial-codesign-err.txt >&2
    echo "  ✗ Code signing failed after 5 attempts." >&2
    exit 1
  fi
  sleep 1
done

echo ""
echo "═══════════════════════════════════════════════"
echo "  ✓ Build successful!"
echo "  Output: $SAVER_PATH"
echo ""
echo "  To install:"
echo "    open \"$SAVER_PATH\""
echo ""
echo "  Or copy manually:"
echo "    cp -R \"$SAVER_PATH\" ~/Library/Screen\\ Savers/"
echo "═══════════════════════════════════════════════"

#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
DMG_TEMP="$BUILD_DIR/dmg_temp"
DMG_PATH="$BUILD_DIR/Dial.dmg"

echo "═══════════════════════════════════════════════"
echo "  Building Dial DMG Installer"
echo "═══════════════════════════════════════════════"

echo ""
echo "→ Step 1: Building binaries..."
"$PROJECT_DIR/build.sh"
"$PROJECT_DIR/build-companion.sh"

echo ""
echo "→ Step 2: Preparing DMG folder structure..."
rm -rf "$DMG_TEMP"
mkdir -p "$DMG_TEMP"

cp -R "$BUILD_DIR/Dial.app" "$DMG_TEMP/"
cp -R "$BUILD_DIR/Dial.saver" "$DMG_TEMP/"

# Create symlinks for easy drag-and-drop installation
echo "  Creating installation symlinks..."
ln -s "$HOME/Library/Screen Savers" "$DMG_TEMP/Screen Savers (Drag Saver Here)"
ln -s /Applications "$DMG_TEMP/Applications (Drag App Here)"

# Add a simple README instruction inside the DMG
cat << 'EOF' > "$DMG_TEMP/Instructions.txt"
Dial Installation Instructions:

1. Drag "Dial.saver" onto "Screen Savers (Drag Saver Here)" to install the screensaver.
2. Drag "Dial.app" onto "Applications (Drag App Here)" to install the Settings app.
3. Open "Dial.app" from your Applications folder to customize colors, lumes, and movement styles.
EOF

echo ""
echo "→ Step 3: Packaging into DMG..."
rm -f "$DMG_PATH"
hdiutil create -volname "Dial" -srcfolder "$DMG_TEMP" -ov -format UDZO "$DMG_PATH"

# Clean up temp folder
rm -rf "$DMG_TEMP"

echo ""
echo "═══════════════════════════════════════════════"
echo "  ✓ DMG successfully created!"
echo "  Output: $DMG_PATH"
echo "═══════════════════════════════════════════════"

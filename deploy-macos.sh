#!/bin/bash
#
# MasterBlaster 2006 - macOS x64 deployment script
#
# Builds a self-contained .app bundle with:
#   - Native game binary (BlitzMax NG, bmk makeapp -t gui, macOS x64 release)
#   - High-resolution icon (all required macOS resolutions, up to 1024x1024)
#   - All game resources packed into Contents/Resources
#   - PDF manuals copied beside the installed .app bundle
#
# Resource path resolution is handled in-game (see the patch at the top of
# source/main.bmx): inside a .app bundle the game switches its working
# directory to the bundle's Contents/Resources folder, so no wrapper
# script is needed and CFBundleExecutable stays a native Mach-O binary.
#
# Usage: ./deploy-macos.sh /path/to/bmk
#
# The bmk path is supplied by the caller — the VS Code task "Deploy: macOS
# app bundle" passes "${config:blitzmax.base.path}/bin/bmk", i.e. the SDK
# configured in the BlitzMax extension setting. This script does not look
# for a BlitzMax installation on its own. A rebuild is always performed so
# the binary contains the resource-path patch from source/main.bmx.

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="MasterBlaster 2006"
BUILD_DIR="$SCRIPT_DIR/build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
STAGING_DIR="$BUILD_DIR/.staging"
STAGING_APP="$STAGING_DIR/$APP_NAME"
STAGING_BUNDLE="$STAGING_APP.app"
ICONSET_DIR="$BUILD_DIR/$APP_NAME.iconset"
ICNS_FILE="$BUILD_DIR/$APP_NAME.icns"
ICON_SOURCE="$SCRIPT_DIR/masterblaster2006.png"
MANUAL_DIR="$SCRIPT_DIR/oldmanual"

# Resource directories to pack into the bundle
RESOURCE_DIRS="data font gfx config music sfx player video"

# ---------------------------------------------------------------------------
# BlitzMax NG build tool (bmk) — supplied by the caller, no discovery
# ---------------------------------------------------------------------------
BMK="${1:-}"

if [ -z "$BMK" ] || [ ! -x "$BMK" ]; then
    echo "Error: path to BlitzMax NG build tool (bmk) required."
    echo "Usually invoked by the VS Code task 'Deploy: macOS app bundle',"
    echo "which passes \${config:blitzmax.base.path}/bin/bmk."
    echo "Usage: ./deploy-macos.sh /path/to/bmk"
    exit 1
fi
echo "  Using bmk: $BMK"

if [ ! -d "$MANUAL_DIR" ]; then
    echo "Error: manual directory not found: $MANUAL_DIR"
    exit 1
fi
MANUAL_FILES=("$MANUAL_DIR"/*.pdf)
if [ ! -f "${MANUAL_FILES[0]}" ]; then
    echo "Error: no PDF manuals found in: $MANUAL_DIR"
    exit 1
fi

mkdir -p "$BUILD_DIR"
trap 'rm -rf "$STAGING_BUNDLE" "$ICONSET_DIR" "$ICNS_FILE"' EXIT

# ---------------------------------------------------------------------------
# Step 1: Generate high-resolution iconset from source icon (plain PNG)
# ---------------------------------------------------------------------------
echo ""
echo "=== Step 1: Generating high-resolution icon ==="

SOURCE_PNG="$ICON_SOURCE"

if [ ! -f "$SOURCE_PNG" ]; then
    echo "Error: icon source not found: $SOURCE_PNG"
    exit 1
fi

rm -rf "$ICONSET_DIR"
mkdir -p "$ICONSET_DIR"

generate_icon() {
    local name="$1"
    local size="$2"
    sips -z "$size" "$size" "$SOURCE_PNG" --out "$ICONSET_DIR/$name" >/dev/null 2>&1
}

generate_icon "icon_16x16.png"        16
generate_icon "icon_16x16@2x.png"     32
generate_icon "icon_32x32.png"        32
generate_icon "icon_32x32@2x.png"     64
generate_icon "icon_128x128.png"      128
generate_icon "icon_128x128@2x.png"   256
generate_icon "icon_256x256.png"      256
generate_icon "icon_256x256@2x.png"   512
generate_icon "icon_512x512.png"      512
generate_icon "icon_512x512@2x.png"   1024

iconutil -c icns "$ICONSET_DIR" -o "$ICNS_FILE"
echo "  Created: $ICNS_FILE"

# ---------------------------------------------------------------------------
# Step 2: Build the game as a native .app bundle (macOS x64, release)
# ---------------------------------------------------------------------------
echo ""
echo "=== Step 2: Building game (bmk makeapp -t gui, macOS x64, release) ==="

rm -rf "$STAGING_BUNDLE"
mkdir -p "$STAGING_DIR"
(cd "$SCRIPT_DIR/source" && "$BMK" makeapp -t gui -r -g x64 -o "$STAGING_APP" main.bmx)

if [ ! -x "$STAGING_BUNDLE/Contents/MacOS/$APP_NAME" ]; then
    echo "Error: Build did not produce $STAGING_BUNDLE/Contents/MacOS/$APP_NAME"
    exit 1
fi
echo "  Built: $STAGING_BUNDLE"

# ---------------------------------------------------------------------------
# Step 3: Post-process the bundle (icon, resources, Info.plist)
# ---------------------------------------------------------------------------
echo ""
echo "=== Step 3: Post-processing bundle ==="

# High-resolution icon
cp "$ICNS_FILE" "$STAGING_BUNDLE/Contents/Resources/$APP_NAME.icns"
echo "  Icon: $APP_NAME.icns (1024x1024)"

# Game resources
for dir in $RESOURCE_DIRS; do
    if [ -d "$SCRIPT_DIR/$dir" ]; then
        echo "  Packing: $dir/"
        cp -R "$SCRIPT_DIR/$dir" "$STAGING_BUNDLE/Contents/Resources/"
        find "$STAGING_BUNDLE/Contents/Resources/$dir" -name ".DS_Store" -delete 2>/dev/null || true
        find "$STAGING_BUNDLE/Contents/Resources/$dir" -name "Thumbs.db" -delete 2>/dev/null || true
    else
        echo "  Warning: resource directory '$dir' not found, skipping."
    fi
done

# Info.plist
cat > "$STAGING_BUNDLE/Contents/Info.plist" << PLIST_EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleExecutable</key>
	<string>$APP_NAME</string>
	<key>CFBundleIconFile</key>
	<string>$APP_NAME.icns</string>
	<key>CFBundleIdentifier</key>
	<string>com.masterblaster.game2006</string>
	<key>CFBundleName</key>
	<string>$APP_NAME</string>
	<key>CFBundleDisplayName</key>
	<string>$APP_NAME</string>
	<key>CFBundleVersion</key>
	<string>1.0</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>LSMinimumSystemVersion</key>
	<string>10.13</string>
	<key>NSHighResolutionCapable</key>
	<true/>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
</dict>
</plist>
PLIST_EOF

plutil -lint "$STAGING_BUNDLE/Contents/Info.plist"

# ---------------------------------------------------------------------------
# Step 4: Install the finished bundle
# ---------------------------------------------------------------------------
echo ""
echo "=== Step 4: Installing app bundle ==="

rm -rf "$APP_BUNDLE"
cp -R "$STAGING_BUNDLE" "$APP_BUNDLE"
rm -rf "$STAGING_BUNDLE"

echo ""
echo "=== Copying PDF manuals beside the app bundle ==="
for manual in "${MANUAL_FILES[@]}"; do
    echo "  Copying: $(basename "$manual")"
    cp "$manual" "$BUILD_DIR/"
done

echo ""
echo "=== Done ==="
echo "App bundle created at: $APP_BUNDLE"
echo "PDF manuals copied to: $BUILD_DIR"
echo ""
echo "Bundle structure:"
find "$APP_BUNDLE" -maxdepth 3 | sort

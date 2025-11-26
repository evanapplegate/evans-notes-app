#!/bin/bash
set -e

APP_NAME="EvansNotesApp"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

# Clean build directory
rm -rf "$BUILD_DIR"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Compile Swift files
swiftc \
    -target x86_64-apple-macosx12.0 \
    -sdk $(xcrun --show-sdk-path --sdk macosx) \
    -o "$MACOS_DIR/$APP_NAME" \
    EvansNotesApp/EvansNotesApp.swift \
    EvansNotesApp/ContentView.swift \
    EvansNotesApp/AppConstants.swift \
    EvansNotesApp/DocumentManager.swift \
    EvansNotesApp/SidebarView.swift \
    EvansNotesApp/EditorView.swift \
    -framework AppKit \
    -framework SwiftUI \
    -framework Combine

# Create Info.plist with actual values
cat > "$CONTENTS_DIR/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleExecutable</key>
	<string>$APP_NAME</string>
	<key>CFBundleIconFile</key>
	<string></string>
	<key>CFBundleIdentifier</key>
	<string>com.evansnotes.app</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>$APP_NAME</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>LSMinimumSystemVersion</key>
	<string>12.7</string>
	<key>NSHumanReadableCopyright</key>
	<string>Copyright © 2024</string>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
</dict>
</plist>
EOF

# Copy icon - use the original icon.png converted to icns
if [ -f "AppIcon.icns" ]; then
    cp AppIcon.icns "$RESOURCES_DIR/AppIcon.icns"
else
    # Fallback: use icon.png directly if icns doesn't exist
    cp icon.png "$RESOURCES_DIR/AppIcon.png"
fi

# Create PkgInfo
echo "APPL????" > "$CONTENTS_DIR/PkgInfo"

echo "Build complete: $APP_BUNDLE"
echo "Run with: open $APP_BUNDLE"


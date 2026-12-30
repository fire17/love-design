#!/bin/sh
set -eu
cd "$(dirname "$0")"
app="../Screen Budget.app/Contents"
mkdir -p "$app/MacOS"
swiftc -O native.swift build/libtaste.a -o "$app/MacOS/ScreenBudget" -framework AppKit
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Screen Budget</string>
<key>CFBundleIdentifier</key><string>local.lovedesign.budget</string>
<key>CFBundleExecutable</key><string>ScreenBudget</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - --timestamp=none "$app/.."

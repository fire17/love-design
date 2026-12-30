#!/bin/sh
set -eu
cd "$(dirname "$0")"
app="Nocturne.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
swiftc -swift-version 5 -target arm64-apple-macosx14.0 main.swift View.swift -framework AppKit -o "$app/Contents/MacOS/Nocturne"
if test -f Nocturne.icns; then cp Nocturne.icns "$app/Contents/Resources"; fi
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>studio.loveways.Nocturne</string>
<key>CFBundleExecutable</key><string>Nocturne</string>
<key>CFBundleName</key><string>Nocturne</string>
<key>CFBundleIconFile</key><string>Nocturne</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$app"
codesign --verify --strict "$app"

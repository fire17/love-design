#!/bin/bash
set -eu
cd "$(dirname "$0")"
app="Field Atlas.app"
mkdir -p "$app/Contents/"{MacOS,Resources}
lib="${FLOW_LIB:-../../skill/love-design/engine/libflow.a}"
if [ ! -f "$lib" ]; then lib="../../engine/libflow.a"; fi
if [ ! -f "$lib" ]; then lib="./libflow.a"; fi
if [ ! -f "$lib" ]; then lib="../engine/libflow.a"; fi
if [ ! -f "$lib" ]; then lib="../../skill/love-design/engine/libflow.a"; fi
if [ ! -f "$lib" ]; then lib="../skill/love-design/engine/libflow.a"; fi
swiftc -swift-version 5 -target arm64-apple-macosx14.0 main.swift "$lib" -framework AppKit -o "$app/Contents/MacOS/Field Atlas"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Field Atlas</string>
<key>CFBundleIdentifier</key><string>studio.loveways.FieldAtlas</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleExecutable</key><string>Field Atlas</string>
<key>CFBundleIconFile</key><string>Atlas</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
if [ ! -f Atlas.icns ]; then
 "$app/Contents/MacOS/Field Atlas" --icon
 iconutil -c icns Atlas.iconset -o Atlas.icns
fi
cp Atlas.icns "$app/Contents/Resources/"
codesign --force --sign - "$app"

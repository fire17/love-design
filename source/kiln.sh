#!/bin/sh
set -eu
cd "$(dirname "$0")"
a="../Kiln.app/Contents"
mkdir -p "$a/MacOS"
swiftc -O kiln/*.swift -o "$a/MacOS/Kiln" -framework AppKit
cat > "$a/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Kiln</string>
<key>CFBundleIdentifier</key><string>local.lovedesign.kiln</string>
<key>CFBundleExecutable</key><string>Kiln</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - --timestamp=none "$a/.."

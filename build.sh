#!/bin/sh
# Builds MacSpecsBar.app, installs it in ~/Applications and opens it.
set -eu
cd "$(dirname "$0")"
swift build -c release
APP="$HOME/Applications/MacSpecsBar.app"
pkill -x MacSpecsBar || true
mkdir -p "$APP/Contents/MacOS"
cp .build/release/MacSpecsBar "$APP/Contents/MacOS/"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>MacSpecsBar</string>
  <key>CFBundleIdentifier</key><string>io.github.paulo-amaral.macspecsbar</string>
  <key>CFBundleName</key><string>MacSpecsBar</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - "$APP"
open "$APP"

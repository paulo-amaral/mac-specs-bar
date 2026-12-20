#!/bin/sh
# Builds MacSpecsBar.app with its widget, installs it in ~/Applications and opens it.
# "./build.sh package" only creates dist/MacSpecsBar.zip for a release.
set -eu
cd "$(dirname "$0")"

ID=io.github.paulo-amaral.macspecsbar
VERSION=1.1.0
MODE="${1:-install}"
if [ "$MODE" = package ]; then OUT=dist; else OUT="$HOME/Applications"; fi
APP="$OUT/MacSpecsBar.app"
APPEX="$APP/Contents/PlugIns/MacSpecsWidget.appex"
TARGET="$(uname -m)-apple-macos14.0"

plist() { # path, executable, identifier, package type, extra keys
  cat > "$1" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>$2</string>
  <key>CFBundleIdentifier</key><string>$3</string>
  <key>CFBundleName</key><string>$2</string>
  <key>CFBundleDisplayName</key><string>$2</string>
  <key>CFBundlePackageType</key><string>$4</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>2</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  $5
</dict>
</plist>
PLIST
}

[ "$MODE" = package ] || pkill -x MacSpecsBar || true
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APPEX/Contents/MacOS"

xcrun swiftc -O -swift-version 6 -target "$TARGET" Sources/Shared/*.swift Sources/App/main.swift \
  -o "$APP/Contents/MacOS/MacSpecsBar"
xcrun swiftc -O -swift-version 6 -target "$TARGET" -parse-as-library -application-extension -module-name MacSpecsWidget \
  -Xlinker -e -Xlinker _NSExtensionMain Sources/Shared/*.swift Sources/Widget/Widget.swift \
  -o "$APPEX/Contents/MacOS/MacSpecsWidget"

plist "$APP/Contents/Info.plist" MacSpecsBar "$ID" APPL "<key>LSUIElement</key><true/>"
plist "$APPEX/Contents/Info.plist" MacSpecsWidget "$ID.widget" 'XPC!' \
  "<key>NSExtension</key><dict><key>NSExtensionPointIdentifier</key><string>com.apple.widgetkit-extension</string></dict>"

codesign --force --sign - --entitlements Widget.entitlements "$APPEX"
codesign --force --sign - "$APP"
if [ "$MODE" = package ]; then
  ditto -c -k --norsrc --keepParent "$APP" dist/MacSpecsBar.zip
else
  pluginkit -a "$APPEX"
  open "$APP"
fi

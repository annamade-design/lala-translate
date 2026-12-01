#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

APP_NAME="Lala Translate"
BUILD_NUMBER="4"
OUTPUT_DIR="$PWD/dist"
BUNDLE_ID="io.github.annamade-design.LalaTranslate"
case "${1:-}" in
  "") ;;
  --review-candidate)
    APP_NAME="Lala Translate 0.1.2 Beta"
    OUTPUT_DIR="$OUTPUT_DIR/review-build-$BUILD_NUMBER"
    BUNDLE_ID="io.github.annamade-design.LalaTranslate.BetaReview"
    ;;
  *) echo "Usage: $0 [--review-candidate]" >&2; exit 2 ;;
esac

swift build -c release
APP="$OUTPUT_DIR/$APP_NAME.app"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/LalaTranslate "$APP/Contents/MacOS/LalaTranslate"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>LalaTranslate</string>
<key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
<key>CFBundleName</key><string>$APP_NAME</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.2</string>
<key>CFBundleVersion</key><string>$BUILD_NUMBER</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>LSUIElement</key><true/>
<key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST
codesign --force --sign - "$APP"
codesign --verify --strict --verbose=2 "$APP"
echo "$APP"
if [[ "${1:-}" == "--review-candidate" ]]; then
  echo "Review the candidate from its build location."
else
  echo "Install this single release copy manually at: /Applications/Lala Translate.app"
fi

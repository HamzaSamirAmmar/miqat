#!/bin/bash
# Builds and launches "Miqat Dev": a Debug build with its own bundle id
# (personal.hamza.miqat.dev), so it runs beside the installed Miqat and keeps
# separate settings and notification permissions. Nothing is installed.
set -euo pipefail
cd "$(dirname "$0")/.."

BUILD_DIR="$PWD/.build/dev"
APP="$BUILD_DIR/Build/Products/Debug/Miqat Dev.app"

xcodebuild -project Miqat.xcodeproj -scheme Miqat -configuration Debug \
  -derivedDataPath "$BUILD_DIR" \
  MIQAT_BUNDLE_ID=personal.hamza.miqat.dev \
  MIQAT_NAME="Miqat Dev" \
  build | tail -3

pkill -f "Miqat Dev.app/Contents/MacOS" 2>/dev/null || true
while pgrep -f "Miqat Dev.app/Contents/MacOS" >/dev/null; do sleep 0.2; done
# macOS keeps the widget extension alive across builds and would go on drawing
# the Live Activity with the old code.
pkill -f "Miqat Dev.app/Contents/PlugIns" 2>/dev/null || true
open "$APP"

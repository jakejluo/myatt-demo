#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DERIVED_DATA="${DERIVED_DATA:-$ROOT_DIR/.build/DerivedData}"
BUNDLE_ID="com.att.demo.myatt"

# 1. Warm simulator (polls bootstatus, no fixed sleeps)
WARM_OUT="$("$ROOT_DIR/scripts/warm_sim.sh")"
echo "$WARM_OUT"
UDID="$(echo "$WARM_OUT" | sed -n 's/.*(\([0-9A-F-]*\)).*/\1/p' | tail -n 1)"

# 2. Generate Xcode project if missing and xcodegen is available
if [ ! -d "$ROOT_DIR/MyATTDemo.xcodeproj" ] && command -v xcodegen >/dev/null 2>&1; then
  (cd "$ROOT_DIR" && xcodegen generate)
fi

# 3. Build for pinned simulator UDID
BUILD_START="$(python3 -c 'import time; print(time.time())')"
xcodebuild \
  -project "$ROOT_DIR/MyATTDemo.xcodeproj" \
  -scheme MyATTDemo \
  -configuration Debug \
  -destination "id=${UDID}" \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  build | tail -n 15
BUILD_END="$(python3 -c 'import time; print(time.time())')"
BUILD_SECS="$(python3 -c "print(f'{($BUILD_END - $BUILD_START):.2f}')")"

APP_PATH="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/MyATTDemo.app"

# 4. Install & launch
xcrun simctl terminate "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
xcrun simctl install "$UDID" "$APP_PATH"
xcrun simctl launch "$UDID" "$BUNDLE_ID"

echo "LAUNCHED: ${BUNDLE_ID} on devin-iphone (${UDID}) — build time ${BUILD_SECS}s"

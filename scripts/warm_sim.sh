#!/usr/bin/env bash
set -euo pipefail

SIM_NAME="${SIM_NAME:-devin-iphone}"
DEVICE_TYPE="${DEVICE_TYPE:-com.apple.CoreSimulator.SimDeviceType.iPhone-17e}"
RUNTIME="${RUNTIME:-com.apple.CoreSimulator.SimRuntime.iOS-26-5}"

find_udid() {
  xcrun simctl list devices -j | python3 -c "
import json, sys
data = json.load(sys.stdin)['devices']
for runtime, devices in data.items():
    for dev in devices:
        if dev['name'] == '${SIM_NAME}' and dev.get('isAvailable'):
            print(dev['udid'])
            sys.exit(0)
"
}

UDID="$(find_udid)"
if [ -z "$UDID" ]; then
  echo "Creating simulator '${SIM_NAME}' (${DEVICE_TYPE}, ${RUNTIME})..."
  UDID="$(xcrun simctl create "${SIM_NAME}" "${DEVICE_TYPE}" "${RUNTIME}")"
fi

STATE="$(xcrun simctl list devices -j | python3 -c "
import json, sys
data = json.load(sys.stdin)['devices']
for runtime, devices in data.items():
    for dev in devices:
        if dev['udid'] == '${UDID}':
            print(dev['state'])
            sys.exit(0)
")"

START_TS="$(python3 -c 'import time; print(time.time())')"
if [ "$STATE" != "Booted" ]; then
  echo "Booting ${SIM_NAME} (${UDID})..."
  xcrun simctl boot "$UDID" || true
fi

# Poll bootstatus until ready (no fixed sleeps)
xcrun simctl bootstatus "$UDID" -b
END_TS="$(python3 -c 'import time; print(time.time())')"
ELAPSED="$(python3 -c "print(f'{($END_TS - $START_TS):.2f}')")"

# Normalize status bar for clean screenshots/demos
xcrun simctl status_bar "$UDID" override \
  --time "9:41" \
  --dataNetwork 5g+ \
  --wifiMode active \
  --wifiBars 3 \
  --cellularMode active \
  --cellularBars 4 \
  --batteryState charged \
  --batteryLevel 100 >/dev/null 2>&1 || true

open -a Simulator --args -CurrentDeviceUDID "$UDID" >/dev/null 2>&1 || true

echo "READY: ${SIM_NAME} (${UDID}) booted in ${ELAPSED}s"

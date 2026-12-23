# myAT&T iOS Demo (`myatt-demo`)

Standalone **SwiftUI** clone of the **myAT&T** iOS app built with 100% synthetic data (zero external auth, JFrog, or live AT&T endpoints) for fast, repeatable macOS iOS Simulator demos.

## 1-Command Build & Launch

```bash
./scripts/run_demo.sh
```

This script:
1. Runs `./scripts/warm_sim.sh`, which ensures a single named iOS Simulator (`devin-iphone`, iPhone 17e / iOS 26.5) exists, boots it, and polls `xcrun simctl bootstatus` (no fixed sleeps) while normalizing the status bar (`9:41`, `5G+`, `100%`).
2. Builds `MyATTDemo` with `xcodebuild` pinned to `-destination id=<UDID>` and `CODE_SIGNING_ALLOWED=NO`.
3. Installs and launches `com.att.demo.myatt` on `devin-iphone`.

## Running Tests

```bash
UDID="$(xcrun simctl list devices -j | python3 -c "import json,sys; d=json.load(sys.stdin)['devices']; print(next(x['udid'] for r in d.values() for x in r if x['name']=='devin-iphone'))")"
xcodebuild test \
  -project MyATTDemo.xcodeproj \
  -scheme MyATTDemo \
  -destination "id=${UDID}" \
  -derivedDataPath .build/DerivedData \
  CODE_SIGNING_ALLOWED=NO
```

## Core Flows (100% Synthetic Data)

- **Account (Home/Overview)** — AT&T Blue Wave header, `MY PAYMENTS` Wireless balance card (`$109.00`), `MY WIRELESS DEVICES` horizontal carousel (`Jordan Miller` iPhone 17 Pro, `Maya Miller` iPhone 17), and 5G+/Fiber status.
- **Bill & Pay** — Balance hero, interactive Make a Payment flow, AutoPay & Paperless toggle, itemized statement breakdown, and payment history.
- **Shop & Wireless Plan Upgrade** — AT&T Discovery hero, Phones/Plans/Accessories categories, and the **Upgrade Checkout** flow (`PlanUpgradeCheckoutView`) with plan selector, AutoPay & Trade-In Promo Credit toggles, live monthly total, and order confirmation.
- **Support & Network Health** — Interactive 5G+ Ultra Capacity speed & latency diagnostics, quick Fiber Gateway/eSIM guides, and live agent chat (`Jane`).

## Demo Runbook

See [`docs/demo-runbook.md`](docs/demo-runbook.md) for the live call prompt and Devin Bot follow-up prompt.

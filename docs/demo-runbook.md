# myAT&T Live Demo Runbook & Devin Bot Follow-Up

## (a) Live Call Prompt — Watch Devin Ship a Live iOS Simulator Change

> In `jakejluo/myatt-demo`, add an interactive "5G+ Coverage & eSIM Quick-Switch" banner card on the Account Home screen right below the `MY PAYMENTS` card that lets Jordan toggle between Primary eSIM (`555.014.8920 • AT&T 5G+`) and Travel eSIM (`International Day Pass • $12/day`) with an instant confirmation pill and matching AT&T `#009FDB`/`#0057B8` styling, then run `./scripts/run_demo.sh` on `devin-iphone`, verify the new toggle live in the iOS Simulator, add a UI test asserting the eSIM state transition, and open a PR with before/after screenshots and a short screen recording.

## (b) Devin Bot Goal Prompt — Ongoing Android Parity & Daily UI Regression Guard

> Maintain `jakejluo/myatt-demo` as the canonical cross-platform myAT&T reference demo by automatically keeping a Jetpack Compose / Kotlin Android port in `android/` at 1:1 visual and functional parity whenever SwiftUI screens or pricing logic in `MyATTDemo/` change on `main`, and running daily headless UI regression checks (unit tests + compact-screen layout/CTA visibility checks on `devin-iphone` and an Android compact emulator) that open a ready-to-review PR with before/after visual diffs and screen recordings whenever any checkout calculation, clipping, or parity drift is detected.

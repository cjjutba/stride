# Stride

**A native iOS running & workout tracker — built to learn iOS deeply.**

Track a run with live GPS, watch your route draw on a map, see live stats
(time / distance / pace), save to Apple Health, and review your history with
charts. Pure native SwiftUI, **$0 to build and run**, fully offline.

This is CJ's first native iOS project — chosen because it exercises more of the
platform than any other beginner app (location, maps, health, background,
charts, Live Activities) — and a credible iOS gig portfolio piece.

## This repo is planned, not yet built

This folder holds the **planning bundle**, authored by a team-lead session. A
separate Claude Code session writes the Swift/SwiftUI; **you build, run, and
preview in Xcode** (simulator + your own iPhone).

```
stride/
  README.md              ← you are here
  design/
    design.md            product spec, phased scope, success criteria
    architecture.md      frameworks, app structure, data flow, testing, $0 notes
    data-model.md        SwiftData models, relationships, units
  prompts/               ← generated AFTER the design is approved
    00-master.md         vision, quality bar, conventions, parallel-agent model
    01..NN-phase-*.md     phase-by-phase, task-by-task build playbook
```

## How to build it (once prompts exist)

1. Open a fresh Claude Code session in this folder (on your Mac, with Xcode installed).
2. Paste `prompts/00-master.md` first (rules + quality bar).
3. Work the phase prompts in order. Code agents write Swift and drive the
   build / run / test / UI-automation loop via **XcodeBuildMCP** (the
   `xcodebuildmcp` skill) on a simulator (e.g. iPhone 17 Pro); **you** drive
   real-device outdoor GPS testing.

> XcodeBuildMCP and its skill load at session **start** — (re)launch the build
> session after the MCP install so the 113 tools are available.

## Stack

Swift + **SwiftUI** · Xcode 26.3 · **CoreLocation** (background) · **MapKit** ·
**HealthKit** · **SwiftData** (on-device DB) · **Swift Charts** · **Foundation
Models** (Apple Intelligence, **on-device** AI) · ActivityKit + WidgetKit (Live
Activities / widgets, later) · UserNotifications · Swift Concurrency ·
XCTest/XCUITest · SwiftLint + SwiftFormat. Build/run/test driven by
**XcodeBuildMCP**. **No third-party dependencies** — pure Apple frameworks.

**Private by design:** 100% on-device data + on-device AI, fully offline (only
MapKit tiles touch the network). Nothing about you ever leaves the phone.

## Cost

**$0** to build and run (Xcode, simulator, your own iPhone on free provisioning).
On-device AI means **no API key or cost**, and XcodeBuildMCP runs locally for
free. The optional App Store / TestFlight listing needs the Apple Developer
Program ($99/year) — only if/when you want public distribution.

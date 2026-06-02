# Stride

**A native iOS running & workout tracker — built to learn iOS deeply, and
private by design.**

Track a run with live GPS, watch your route draw on a map, see live stats
(time / distance / pace), save to Apple Health, and review your history with
charts and an **on-device Apple Intelligence** weekly insight. Pure native
SwiftUI, **$0 to build and run**, fully offline — the only network use is Apple's
MapKit tiles.

> CJ's first native iOS project — chosen because it exercises more of the
> platform than any other beginner app (location, maps, health, background,
> charts, Live Activities, on-device AI) — and a credible iOS portfolio piece.

## What it does

- **Live run tracking** — start / pause / resume / stop with big, accessible
  live stats and a route polyline on a `MapKit` map. Background + screen-lock
  tracking via `CoreLocation` (always authorization).
- **A unit-tested tracking engine** — distance (Haversine, accuracy/jitter/
  speed-glitch filtered), moving time (excludes pauses), current & average pace,
  and per-km/mile splits — with **no dependency on `CLLocationManager`**, so the
  math is fully unit-tested with scripted location sequences.
- **Crash-safe persistence** — runs save to **SwiftData** (Run + route points +
  splits); an in-progress run is checkpointed from the location stream (works in
  the background) and recoverable after a force-quit.
- **Apple Health** — completed runs write an `HKWorkout` (.running) with
  distance, active energy, and an `HKWorkoutRoute`.
- **History, detail & charts** — browse runs, see a static route map + per-split
  table, and **Swift Charts** for weekly mileage and pace trend.
- **Modern iOS flair** — a **Live Activity + Dynamic Island** during a run, a
  home-screen **WidgetKit** widget (weekly stats + quick start), local
  notifications (daily reminder + opt-in milestone alerts), and a Siri/Shortcuts
  **"Start a run"** App Intent.
- **On-device AI insight** — a weekly running summary generated entirely on
  device by the **Foundation Models** framework (no key, no network); degrades
  gracefully to charts-only when Apple Intelligence isn't available.
- **Accessible** — VoiceOver labels + live regions for live stats, Dynamic Type,
  AA contrast, reduced motion, and chart value summaries.

## Privacy

**100% on-device.** All data lives in a local SwiftData store; the AI runs
on-device; there is **no account, no analytics, no servers, and no third-party
SDKs.** The only network use is Apple's MapKit map tiles. Verified: there is no
`URLSession` usage anywhere in the app.

## Stack

Swift 6 (strict concurrency) · **SwiftUI** · Xcode 26.3 / **iOS 26** ·
**CoreLocation** (background) · **MapKit** · **HealthKit** · **SwiftData** ·
**Swift Charts** · **ActivityKit + WidgetKit** · **AppIntents** ·
**UserNotifications** · **Foundation Models** (on-device AI) · XCTest/XCUITest ·
SwiftLint + SwiftFormat. **First-party Apple frameworks only — no third-party
dependencies.**

## Build & run

The Xcode project is generated from `project.yml` with
[XcodeGen](https://github.com/yonyz/XcodeGen) (a dev-only tool — never linked
into the app). The generated `Stride.xcodeproj` is git-ignored.

```bash
brew install xcodegen swiftlint swiftformat   # one-time
cd ~/Projects/stride
xcodegen generate
open Stride.xcodeproj                          # then ⌘R on an iPhone 17 Pro sim
```

The build / run / test loop is driven via **XcodeBuildMCP**; see
[`docs/testing.md`](docs/testing.md) for the gate, the GPX simulated-run fixture,
and which checks require a real device.

**On device:** pick your Apple ID + iPhone in Xcode to sign and run (free
personal provisioning). Real outdoor GPS, Apple Health writes, Live Activity /
Dynamic Island, the home-screen widget, Siri, and the Apple Intelligence insight
are confirmed on-device (the simulator can't fully exercise these).

## Project layout

```
Stride/            app: Models (SwiftData), Features (RunTracking / History /
                   Insight / Settings), Services (Location / Health / Live
                   Activity / Notifications / Widget), Persistence, DesignSystem,
                   Support, Permissions, Intents
StrideWidgets/     Widget extension: run Live Activity + home-screen widget
Shared/            types shared by the app + widget (activity attributes, snapshot)
StrideTests/       XCTest (88 tests) + fakes/fixtures
StrideUITests/     XCUITest flows
design/            product / architecture / data-model specs
prompts/           the phase-by-phase build playbook
BUILD_LOG.md       per-task commit + gate record
```

## Cost

**$0** to build and run (Xcode, simulator, your own iPhone on free provisioning).
On-device AI means **no API key or cost**. App Store / TestFlight needs the Apple
Developer Program ($99/year) — only if/when public distribution is wanted.

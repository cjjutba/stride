# Stride — Architecture

**Date:** 2026-06-02
**Status:** Draft for approval.

## Principles

- **Pure native, first-party only.** SwiftUI + Apple frameworks, **no
  third-party dependencies**. Free, and the point is to learn the platform.
- **Private by design — on-device & offline, $0.** No backend, no account, no
  analytics. SwiftData is the local store; Apple Health is the system-of-record
  beyond it. The app uploads nothing; the only network use is MapKit tile
  rendering. Even the AI runs **on-device** (Apple Intelligence / Foundation
  Models), so nothing leaves the phone.
- **Modern Swift.** Swift Concurrency (async/await), the Observation framework
  (`@Observable`), value types where sensible, no force-unwraps in critical paths.
- **Production-grade for native.** Handled permission/error states, accessibility,
  XCTest + XCUITest, clean SwiftLint/SwiftFormat.

## Platform targets

- **Xcode 26.3 / iOS 26 SDK** (CJ's installed toolchain). **Deployment target
  iOS 26** — required for the **Foundation Models** framework (Apple's on-device
  LLM) and clean access to SwiftData, Swift Charts, the Observation framework,
  and Live Activities. (Re-verify exact versions at build time.)
- **Apple Intelligence requirement:** the on-device AI needs an Apple
  Intelligence–capable device (A17 Pro / M-series) with the feature enabled.
  The app **checks `SystemLanguageModel` availability at runtime** and degrades
  gracefully where it's unavailable — every non-AI feature is unaffected.
- **Build/run/test via XcodeBuildMCP**, not raw `xcodebuild`/`xcrun`/`simctl`
  (see Testing & verification).
- iPhone first. Apple Watch and iPad are explicitly out of scope for now.

## App structure (target)

```
Stride/                         app target
  StrideApp.swift               @main, app lifecycle, ModelContainer
  Models/                       SwiftData @Model types (Run, RoutePoint, Split, Preferences)
  Features/
    RunTracking/                live run: views + @Observable RunSessionStore
    History/                    list, detail (map + splits), charts
    Settings/                   units, reminders, AI key entry
  Services/
    LocationManager.swift       CLLocationManager wrapper (async stream of updates)
    HealthKitManager.swift      authorization + save HKWorkout + route
    InsightService.swift        (Phase 5) on-device Apple Intelligence weekly insight
  DesignSystem/                 colors, typography, reusable views
  Support/                      Measurement/units helpers, formatters
StrideWidgets/                  (Phase 4) Widget extension: Live Activity + home-screen widget
StrideTests/                    XCTest unit tests
StrideUITests/                  XCUITest UI tests
```

- **Pattern:** SwiftUI views backed by `@Observable` stores/services (MV, not
  heavyweight MVVM). Each service has one clear job and is independently testable.

## Key components

- **LocationManager** — wraps `CLLocationManager`; requests "when in use" then
  "always" (for background); enables background location updates; exposes an
  `AsyncStream` of filtered `CLLocation`s (accuracy/distance filtered). Owns the
  authorization state machine.
- **RunSessionStore** (`@Observable`) — drives an active run: accumulates
  distance (great-circle between fixes), elapsed time, current/avg pace, the
  route point array, and split computation; pause/resume/stop. Pure-ish and
  unit-tested with a fed sequence of locations.
- **HealthKitManager** — requests authorization; on save, writes an `HKWorkout`
  (running) with distance + energy and an `HKWorkoutRoute` from the GPS points.
- **MapKit** — SwiftUI `Map` with a `MapPolyline` overlay following the live
  route; recenters on the user; static route render on the detail screen.
- **Swift Charts** — weekly mileage bars + pace-trend line on History/detail.
- **(Phase 4) ActivityKit + WidgetKit** — a Live Activity (lock screen +
  Dynamic Island) updated from the RunSessionStore; a home-screen widget for
  weekly stats / quick start.
- **(Phase 5) InsightService** — uses the **Foundation Models** framework
  (`SystemLanguageModel` / `LanguageModelSession`) **on-device** to turn the
  week's aggregates into a short narrative + a suggestion. Structured output via
  guided generation (`@Generable` / `@Guide`). **No API key, no network** —
  fully private. Guards on `SystemLanguageModel.availability` and degrades to
  charts-only when Apple Intelligence isn't available. (Optional extension:
  **App Intents** to expose "Start a run" to Siri / Shortcuts.)

## Data flow

```
CLLocationManager → LocationManager (AsyncStream)
   → RunSessionStore (distance/pace/route/splits, live)
   → SwiftUI views (live stats + Map polyline)
On stop:
   RunSessionStore → SwiftData (persist Run + RoutePoints + Splits)
                  → HealthKitManager (HKWorkout + HKWorkoutRoute)
History/detail/charts read from SwiftData via @Query.
(Phase 4) RunSessionStore → ActivityKit (Live Activity updates).
(Phase 5) Weekly aggregates → InsightService → on-device Foundation Models → narrative card (no network).
```

## Testing & verification (the gate)

- **Tooling — XcodeBuildMCP:** all build / run / test / UI-automation / log /
  debug operations go through **XcodeBuildMCP** (the `xcodebuildmcp` skill —
  113 tools: build, boot simulator, install, launch, tap/type/screenshot,
  capture logs, attach LLDB), **never** raw `xcodebuild`/`xcrun`/`simctl`.
- **Unit (XCTest):** RunSessionStore math (distance, pace, splits) fed a
  scripted location sequence; units/Measurement conversions; formatters; the
  insight path with the on-device model **availability-stubbed** (test both the
  generated-narrative and the degraded charts-only branch).
- **UI (XCUITest):** start → (simulated GPX route) → stop → see it in history;
  permission-denied paths — driven via XcodeBuildMCP UI automation on a
  simulator (e.g. iPhone 17 Pro).
- **GPS in CI:** the simulator replays a **GPX route file** so tracking is
  testable headlessly; **real outdoor accuracy testing is CJ's job on-device.**
- **Apple Intelligence in simulator:** Foundation Models runs in the simulator
  only if the host Mac supports Apple Intelligence; tests must not depend on it —
  they stub availability and assert graceful degradation either way.
- **Gate per task:** XcodeBuildMCP **build + test** on a simulator green ·
  SwiftLint clean · reviewer agent PASS · handled states · committed. **Plus**
  a manual on-device smoke for anything GPS/Health/Live-Activity/AI related,
  which CJ performs (the playbook flags exactly which tasks need it).

## $0 confirmation

Xcode, simulator, and personal-device provisioning are free. No servers, no
third-party dependencies, no paid APIs — the Phase-5 insight runs **on-device**
via Apple Intelligence (Foundation Models), so there's no API cost and no key at
all. XcodeBuildMCP itself is free (runs locally via `npx`). App Store/TestFlight
($99/yr) is out of scope until wanted.

# Stride — Product Design

**Date:** 2026-06-02
**Status:** Draft for approval (design must be signed off before build prompts are written).
**One-liner:** A native iOS running & workout tracker — built to learn iOS deeply.

## Why this exists

Two goals, equally weighted:

1. **Explore everything about iOS.** CJ is a strong web/React engineer with no
   native iOS experience. A GPS running tracker is the ideal first native app
   because it forces breadth across the platform: SwiftUI, Swift Concurrency,
   CoreLocation + background execution, MapKit, HealthKit, SwiftData
   persistence, Swift Charts, and (later) Live Activities, WidgetKit, and
   notifications. Few beginner apps touch this much surface area.
2. **Open iOS gigs.** A polished, genuinely-native app that uses real Apple
   frameworks (not a web wrapper) is a credible "iOS developer" portfolio piece.

It's also **genuinely useful** — CJ tracks his own runs in it — which keeps the
product decisions honest and the case study real.

## Constraints

- **$0 to build and run.** Xcode, the simulator, and CJ's own iPhone (free
  personal provisioning) cost nothing. No backend, no server. The optional App
  Store / TestFlight listing needs the Apple Developer Program ($99/yr) — out of
  scope until/unless wanted.
- **Pure native, no third-party dependencies.** First-party Apple frameworks
  only — keeps it free, and the learning honest.
- **Private by design — on-device & offline.** All data lives on-device
  (SwiftData); no account, no servers, no analytics, no cloud — the app uploads
  nothing. Even the AI runs **on-device** (Apple Intelligence), so nothing
  leaves the phone. (The one network use is Apple's **MapKit tiles** to *render*
  the map; GPS tracking and all data work fully offline.) This privacy posture
  is a deliberate selling point and a gig-portfolio differentiator.

## Phased scope

The project deliberately spans the platform over phases. **v1 (ship-it) =
Phases 1–3** — a complete, usable run tracker. Phases 4–5 add the "wow" and the
optional AI signature.

- **Phase 1 — Foundation:** Xcode project, SwiftUI app structure, SwiftData
  models, navigation/tab structure, design system, permission flows
  (location + health), tooling (SwiftLint/SwiftFormat), CI via `xcodebuild`.
- **Phase 2 — Core tracking (the heart):** start/pause/stop a run; live GPS via
  CoreLocation with **background** tracking; live stats (elapsed time, distance,
  current/avg pace); a live map drawing the route as a polyline.
- **Phase 3 — History & Health:** persist completed runs (SwiftData) and write
  them to **Apple Health** (HKWorkout + route); run detail (map + per-km/mi
  splits); history list; **Swift Charts** (weekly mileage, pace trend).
- **Phase 4 — Modern iOS flair:** **Live Activity + Dynamic Island** showing the
  live run on the lock screen; a **home-screen widget** (weekly stats / quick
  start); local notifications (run reminders, milestone alerts).
- **Phase 5 — Polish + on-device AI + launch:** empty/error/permission-denied
  states; accessibility (VoiceOver, Dynamic Type, contrast); XCTest + XCUITest;
  an **on-device Apple Intelligence** weekly insight (Foundation Models
  framework — no key, no network, fully private), runtime availability-checked
  with graceful fallback; TestFlight + portfolio screenshots/recording.

## Key product decisions

- **Units:** support km **and** miles via a settings toggle, using Foundation
  `Measurement` types (`UnitLength`, `UnitSpeed`) — idiomatic and correct.
- **No account / no cloud, ever.** Apple Health is the system of record beyond
  the local store; iCloud (private CloudKit) sync is a possible future option,
  not v1. No third-party servers at any point.
- **AI is on-device Apple Intelligence (Phase 5).** The weekly insight uses the
  **Foundation Models** framework (Apple's on-device LLM) — no API key, no
  network, nothing leaves the phone. It's runtime availability-checked (Apple
  Intelligence needs an A17 Pro / M-series device with the feature enabled) and
  degrades gracefully to the charts/numbers when unavailable. On-brand *and*
  maximally private — and $0, since there's no API to pay for.

## Success criteria

- CJ tracks his real runs in it (the genuine-use test).
- Demonstrates correct, idiomatic use of the core Apple frameworks above.
- Live GPS tracking is accurate and survives backgrounding / screen-lock.
- Runs at **$0**; works fully offline (data + AI both on-device).
- **Private by design:** zero user data leaves the device; on-device AI; no
  account, no analytics — a clean privacy story for the portfolio/gig pitch.
- Production bar (for native): no force-unwraps in critical paths, handled
  permission/error states, accessible, XCTest + XCUITest passing, clean
  SwiftLint.
- Becomes a `Project` entry on cjjutba.com (screenshots + recording; `liveUrl`
  optional, since native apps may not have a public URL without App Store).

## Workflow note

Same team-lead/handoff as Cue & Sift, with one difference: **Claude writes the
Swift and drives the build/run/test loop through XcodeBuildMCP** (113 tools —
build, boot simulator, install, launch, UI automation, logs, debugging — via the
`xcodebuildmcp` skill, *not* raw `xcodebuild`/`xcrun`/`simctl`). Toolchain:
**Xcode 26.3**, simulators incl. iPhone 17 Pro. The build/test gate runs on a
simulator (GPS simulated via a GPX route file); **CJ drives real-device outdoor
GPS testing**, which the simulator can't fully exercise.

> Note: the XcodeBuildMCP tools and skill load at session start — the build
> session must be (re)started after the MCP install for them to be available.

# Stride — case study draft (for cjjutba.com `projects.ts`)

A fact-checked draft. Every claim below is verifiable against the code / build
log — **no invented numbers** (no user counts, downloads, or performance figures
that weren't measured).

## Tagline

> A private, on-device native iOS run tracker — live GPS, Apple Health, and an
> on-device Apple Intelligence weekly insight. 100% offline, $0, no third-party
> SDKs.

## Summary

Stride is a native SwiftUI running tracker built to learn iOS deeply and serve as
a portfolio piece. It tracks a run with live GPS and a live route map, computes
distance/pace/splits on a fully unit-tested engine, persists runs to SwiftData
with crash recovery, writes workouts to Apple Health, and surfaces history with
Swift Charts. Modern-iOS touches — a Live Activity + Dynamic Island, a
home-screen widget, notifications, and a Siri "Start a run" intent — sit
alongside the signature feature: a weekly running insight generated **entirely
on-device** by Apple's Foundation Models framework. Nothing about the user ever
leaves the phone; the only network use is Apple's MapKit map tiles.

## Highlights (all verifiable)

- **Pure native, first-party only** — Swift 6 (strict concurrency), SwiftUI,
  iOS 26. No third-party dependencies (verified: no SPM packages).
- **100% on-device & private** — local SwiftData store, on-device AI, no account,
  no analytics, no servers. **No `URLSession` usage anywhere** except MapKit
  tiles (audited).
- **On-device Apple Intelligence** — a `@Generable` weekly insight via the
  Foundation Models framework (`SystemLanguageModel` / `LanguageModelSession`),
  no API key or network, with graceful degradation to charts when unavailable.
- **Testable architecture** — system frameworks (CoreLocation, HealthKit,
  notifications, the AI) wrapped behind protocols; the tracking engine has no
  `CLLocationManager` dependency and is unit-tested with scripted location
  sequences. **88 automated tests** (XCTest + XCUITest) pass via XcodeBuildMCP.
- **Resilient** — every location/health/notification permission state handled;
  an in-progress run is checkpointed from the location stream (background-safe)
  and recoverable after a force-quit.
- **Production bar** — no force-unwraps in critical paths; SwiftLint +
  SwiftFormat clean; VoiceOver, Dynamic Type, AA contrast, reduced motion.
- **$0** — Xcode, simulator, free personal provisioning; on-device AI means no
  API cost.

## Frameworks used (real)

SwiftUI · Swift Concurrency · CoreLocation (background) · MapKit · HealthKit ·
SwiftData · Swift Charts · ActivityKit · WidgetKit · App Intents ·
UserNotifications · Foundation Models · XCTest / XCUITest.

## Suggested `projects.ts` entry shape

```ts
{
  slug: "stride",
  title: "Stride",
  tagline: "Private, on-device native iOS run tracker with on-device AI",
  summary: "A native SwiftUI running tracker: live GPS + route map, a unit-tested " +
    "tracking engine, SwiftData persistence with crash recovery, Apple Health sync, " +
    "Swift Charts, a Live Activity + widget, and an on-device Apple Intelligence " +
    "weekly insight. 100% on-device and offline (only MapKit tiles use the network), " +
    "no third-party dependencies, $0 to run.",
  highlights: [
    "100% on-device & private — no account, analytics, servers, or third-party SDKs",
    "On-device Apple Intelligence (Foundation Models) weekly insight — no key, no network",
    "Unit-tested tracking engine (distance/pace/splits) with 88 automated tests",
    "Live Activity + Dynamic Island, home-screen widget, Siri 'Start a run' intent",
    "Apple Health workouts + routes; crash-safe SwiftData persistence",
  ],
  tech: ["Swift 6", "SwiftUI", "CoreLocation", "MapKit", "HealthKit", "SwiftData",
    "Swift Charts", "ActivityKit", "WidgetKit", "App Intents", "Foundation Models"],
  liveUrl: null, // native app — no public URL without App Store
  // screenshots / recording captured on-device by CJ
}
```

## Assets to capture on-device (CJ)

- The run screen mid-run (live stats + route drawing).
- The Live Activity on the lock screen + Dynamic Island.
- History with the AI insight card + charts.
- A short screen recording of a start→stop run.

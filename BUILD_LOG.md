# Stride — Build Log

One line per task: the commit, the Definition-of-Done gate result, and any
pending on-device smoke that only CJ can perform. Gate per `prompts/00-master.md`:
XcodeBuildMCP **build** + **test** green on the iPhone 17 Pro simulator (iOS 26.2),
SwiftLint clean, reviewer PASS, handled states, committed.

**Toolchain:** Xcode 26.3 · Swift 6.2.4 · iPhone 17 Pro sim (iOS 26.2) ·
XcodeGen 2.45.4 · SwiftLint 0.63.3 · SwiftFormat 0.61.1. Project generated from
`project.yml` (the `.xcodeproj` is git-ignored — run `xcodegen generate`).

> **Decision (Task 1.1):** the plan said "scaffold via XcodeBuildMCP," but the
> scaffolding workflow was not enabled in this session (simulator workflow only).
> Per CJ's call, the project is generated with **XcodeGen** (a dev-only tool, never
> linked into the app — the app stays 100% first-party Apple). The `.xcodeproj` is
> git-ignored; `project.yml` is the source of truth.

## Phase 1 — Foundation

| Task | Summary | Gate | On-device smoke |
|---|---|---|---|
| 1.1 | Scaffold SwiftUI app `Stride` (iOS 26, Swift 6 strict concurrency) via XcodeGen; folder structure per `architecture.md`; app entry; SwiftLint/SwiftFormat configs; `.gitignore`; git init. | ✅ build SUCCEEDED · launches in sim (screenshot) · SwiftLint + SwiftFormat clean · self-verified | — |
| 1.2 | Design system (Spacing/Radius/Metrics, semantic `StrideColor` tokens, Dynamic-Type typography, `StatTile`/`PrimaryButton`/`strideCard`) + `@Observable` `AppNavigation` + `RootTabView` (Run/History/Settings, modern `Tab` API) with placeholder screens. | ✅ build + launch green · tab shell renders (screenshot) · SwiftLint/SwiftFormat clean · adversarial reviewer PASS (fixed: AA contrast via `AccentFill`, tokenized control height, `@ScaledMetric` glyph, `Layout`→`Metrics` to dodge SwiftUI protocol clash) | — |
| 1.3 | SwiftData `@Model` types (`Run`/`RoutePoint`/`Split`/`Preferences`) with ordered+cascade relationships, SI units; resilient `StrideModelContainer` (in-memory fallback), `PersistenceService` (completed/in-progress/preferences/delete), `DemoData` seed. Container wired into app. | ✅ **build + 10/10 tests green** (cascade delete, ordered sort, query filtering, singleton, relationship round-trip) · SwiftLint/SwiftFormat clean · adversarial reviewer PASS (fixed test container lifetime + import-sort tool conflict) | — |
| 1.4 | Protocol abstractions `LocationProviding` + `HealthStore` (over CoreLocation/HealthKit) with test fakes; unified `PermissionStatus` (+ CL/HK mappings); reusable `PermissionNeededView` handling all 4 auth states (request / Open Settings / restricted / authorized); Info.plist location+health usage strings + `UIBackgroundModes=[location]`. Real managers deferred to 2.2/3.2 per plan. | ✅ **build + 18/18 tests green** (fakes mockable, stream delivery, status mappings) · SwiftLint/SwiftFormat clean · adversarial reviewer PASS (hardened fake pause/resume semantics + live-consumer test) | — |
| 1.5 | Build/test harness: GPX fixture (`run-route.gpx`, 20 timestamped points) wired as a test-bundle resource; `GPXRoute` parser + `GPXFixtureTests` (proves fixture usable, feeds Phase 2.2 replay provider); GitHub Actions CI workflow (secondary to the local MCP gate); `docs/testing.md`. | ✅ **build + 19/19 tests green** via XcodeBuildMCP `test_sim` · GPX fixture loads + parses · SwiftLint/SwiftFormat clean · self-verified | CI workflow unverified (no GitHub remote) |

**✅ Phase 1 exit criteria met:** project builds + launches in the simulator;
SwiftData persists (10 persistence tests); system services mockable behind
protocols (8 abstraction tests); build/test/UI gate green via XcodeBuildMCP
(19/19); GPX fixture usable; `BUILD_LOG.md` maintained. No on-device smokes
required in Phase 1. → Proceed to Phase 2 (tracking).

## Phase 2 — Core tracking

| Task | Summary | Gate | On-device smoke |
|---|---|---|---|
| 2.1 | `RunSessionStore` `@Observable` engine (TDD): Haversine distance (accuracy/jitter/speed/out-of-order filtered), moving time excl. pauses (injected clock), current+avg pace, idle→active→paused→active→stopped state machine, per-km/mile splits (unit locked at start). `GeoMath` Haversine, `SplitData` value type. No CoreLocation-manager dependency. | ✅ **build + 41/41 tests green** (jitter, paused gaps, zero movement, unit switch, glitch timestamps, multi-split) · SwiftLint/SwiftFormat clean · adversarial reviewer PASS (**found+fixed a real bug:** `deltaTime<=0` bypassed the speed filter → phantom distance) | — (pure logic; real GPS in 2.2) |
| 2.2 | Real `LocationManager: LocationProviding` over `CLLocationManager` (always-auth, background updates, accuracy/distance filter, `@MainActor` delegate via `assumeIsolated`); `ReplayLocationProvider` + `SyntheticRoute` for simulator runs; `RunSessionFactory` (launch-arg provider selection); `RunSessionStore` injected into the app. `LocationProviding` made `@MainActor`. | ✅ **build + 43/43 tests green** (replay→engine integration drives the GPX fixture through the real engine) · SwiftLint/SwiftFormat clean · adversarial reviewer: **adapter correct-by-construction** (concurrency safe, background config correct, no force-unwraps) | 🔴 **CJ on-device smoke (with 2.3):** real outdoor run tracks accurately + survives backgrounding / screen-lock |
| 2.3 | Live run UI: permission-gated `RunView` (requests auth → escalates to always on start), big Dynamic-Type live stats (time/distance/pace, monospaced, numeric transitions, VoiceOver live regions), state-driven controls (start/pause/resume/stop + confirm), haptics, keep-awake. `Duration`/`Distance`/`Pace` formatters. Store exposes observed `authorizationStatus`. | ✅ **build + 53/53 tests green** incl. **`testSimulatedRunCycle` XCUITest** (start→pause→resume→stop via replay) + 9 formatter tests · render confirmed (screenshot) · SwiftLint/SwiftFormat clean · adversarial reviewer PASS (**fixed:** keep-awake re-arm on tab return, a11y `updatesFrequently` placement) | 🔴 **CJ on-device smoke (with 2.2):** prompt appears, real run tracks live, screen stays awake |
| 2.4 | Live map: `RunMapView` (SwiftUI `Map` + `MapPolyline` route, `UserAnnotation`, recenter control, compass/scale), `RouteDecimator` (caps route to ~300 pts for smooth render). Integrated into `RunView` (time → map → compact stat strip → controls). | ✅ **build + 57/57 tests green** (4 decimator tests; UI cycle still green) · live map + route layout confirmed (screenshot, Apple Maps tiles) · SwiftLint/SwiftFormat clean · self-verified | 🔴 **CJ on-device smoke (with 2.2):** route renders live + smoothly on a real run |

**✅ Phase 2 exit criteria met (pending CJ on-device confirmations):** Stride
records a run end-to-end — permission-gated start, live GPS via the protocol
(real `LocationManager`), live stats + live map, on a fully unit-tested engine
(41 engine/replay tests). Simulator-verified via the replay pipeline + UI cycle;
gate green (57/57). **🔴 Awaiting CJ's on-device smoke:** real outdoor run tracks
accurately, survives backgrounding/screen-lock, and the map looks right. →
Proceed to `03-phase-history-health.md` (persistence + Health + history + charts).

## Phase 3 — History & Health

| Task | Summary | Gate | On-device smoke |
|---|---|---|---|
| 3.1 | Persist a completed run: `RunRecorder` saves Run + RoutePoints (incremental append) + Splits on stop; **background-safe checkpointing** (driven by the engine's `onCheckpoint` callback fired during location ingestion + a flush on `scenePhase.background` — not a foreground timer) + recovery alert on launch (`restore(from:)` re-seeds the engine to paused; resume or discard). | ✅ **build + 64/64 tests green** (7 recorder tests inc. **no duplicate run after recover→resume→finish** and **checkpoint fires from ingestion**) · SwiftLint/SwiftFormat clean · adversarial reviewer **found 2 critical data-loss bugs → both fixed** (foreground-only checkpointing missed backgrounded runs; final-save failure silently swallowed) | — |
| 3.3 | History list: `@Query` of completed runs (newest first) → `RunRow` summary (date/distance/duration/pace), `ContentUnavailableView` empty state, swipe delete-with-confirm, `NavigationLink` to detail. Launch args for deterministic UI tests/screenshots (`-StrideResetStore`/`-StrideSeedDemo`/`-StrideStartTab`); richer `DemoData`. | ✅ **build + 65/65 tests green** incl. **`testHistoryListShowsRunsAndDeletes` XCUITest** (list → detail → delete) · list renders (screenshot, 6 varied runs) · SwiftLint/SwiftFormat clean | — |
| 3.4 | Run detail: static route map (`RunMapView` fitted to the route, no user marker), summary stats (distance/duration/avg pace/energy/elevation), and a per-split table (lap/pace/time) with VoiceOver values. | ✅ **build + 65/65 tests green** (history UITest extended to open the detail + assert summary & splits) · SwiftLint/SwiftFormat clean | — |
| 3.5 | Swift Charts on History: `WeeklyStats` aggregation (pure, weekly buckets incl. empty weeks, distance-weighted pace) + `RunChartsView` (weekly-distance bars + pace-trend line with pace-formatted axis, 4/8/12-week selector, per-mark VoiceOver labels → audio graph). | ✅ **build + 70/70 tests green** (5 `WeeklyStats` tests; numbers reconcile) · charts render (screenshot) · SwiftLint/SwiftFormat clean | — |
| 3.2 | Apple Health: real `HealthKitManager: HealthStore` (HKWorkoutBuilder → HKWorkout `.running` + distance/energy samples + HKWorkoutRoute) behind a `@MainActor` protocol; `HealthSyncService` (request auth → write → store workout UUID on `Run`; non-blocking, idempotent) wired into End-Run; `DisabledHealthStore` for sim/UI-test modes; HealthKit entitlement. | ✅ **build + 75/75 tests green** (5 sync tests: writes+UUID, skips unavailable/denied/already-synced/in-progress) · entitlement builds on sim · SwiftLint/SwiftFormat clean | 🔴 **CJ on-device smoke:** a finished run appears in the **Apple Health** app with its route + distance (needs CJ's Apple ID to provision HealthKit) |

**✅ Phase 3 exit criteria met = v1 ship-it (pending CJ Health smoke):** a complete
tracker — record → persist (with crash recovery) → sync to Apple Health → browse
history → run detail (map + splits) → charts. Gate green (75/75). **🔴 Awaiting
CJ on-device:** the Apple Health write (run appears in Health with route). →
Proceed to `04-phase-flair.md` (Live Activity / widget / notifications).

## Phase 4 — Modern iOS flair

| Task | Summary | Gate | On-device smoke |
|---|---|---|---|
| 4.1 | Live Activity + Dynamic Island: new **`StrideWidgets` Widget Extension** target (XcodeGen, App Group, shared `RunActivityAttributes`); `RunLiveActivity` (lock-screen layout + compact/minimal/expanded Dynamic Island); `LiveActivityController` start/throttled-update(~2s)/end driven from `RunView` + the engine's background checkpoint path; `NSSupportsLiveActivities`. (`@preconcurrency import ActivityKit` since `Activity` isn't Sendable.) | ✅ **build + 75/75 tests green** (widget extension builds + embeds; run-cycle UITest still green) · SwiftLint/SwiftFormat clean | 🔴 **CJ on-device smoke:** Live Activity shows + updates on the lock screen and Dynamic Island during a run, and ends correctly (simulator can't fully exercise these) |
| 4.2 | Home-screen widget: `WidgetStatsSnapshot` + `WidgetStatsStore` (App Group shared store); `WidgetUpdater` writes the snapshot (this-week distance/run-count + weekly bars) and reloads timelines on launch/save/delete; `StrideStatsWidget` (small + medium with a mini bar chart) with a `stride://start` deep link handled by the app (`onOpenURL` → Run tab) + `CFBundleURLTypes`. | ✅ **build + 77/77 tests green** (2 snapshot round-trip tests) · SwiftLint/SwiftFormat clean | 🔴 **CJ on-device smoke:** widget shows weekly stats on the home screen and deep-links to start a run |
| 4.3 | Notifications + Settings: `NotificationScheduling` protocol + real `NotificationManager` (UNUserNotificationCenter) + fake; daily run reminder (auth → `UNCalendarNotificationTrigger`) + opt-in in-run milestone alerts (engine `onSplit` → per-km/mi notification); `PreferencesStore` (singleton `Preferences` + side effects). Rebuilt **Settings** (functional unit picker now used app-wide, reminder toggle/time, milestone toggle, privacy, version). `Preferences.milestoneAlertsEnabled` added. | ✅ **build + 82/82 tests green** (5 preferences/notification tests: schedule, deny-revert, cancel, milestone gating, unit persist) · Settings renders (screenshot) · SwiftLint/SwiftFormat clean | (logic fully tested; reminders/milestones firing best seen on-device) |
| 4.4 | App Intents / Siri: `StartRunIntent` (`openAppWhenRun`) + `StrideAppShortcuts` (Siri phrases) → writes a `StartRunSignal` to the App Group; the app consumes it on launch / becoming active → jumps to the Run tab. | ✅ **build + 82/82 tests green** · SwiftLint/SwiftFormat clean | 🔴 **CJ on-device smoke:** "Start a run" works from Shortcuts / Siri |

**✅ Phase 4 exit criteria met (pending CJ on-device confirmations):** Live
Activity + Dynamic Island, home-screen widget, notifications (reminders +
milestones), and a Siri/Shortcuts "Start a run" intent — all build + gate green
(82/82). **🔴 Awaiting CJ on-device:** Live Activity/Dynamic Island, the widget
on a home screen, and the Siri shortcut (the simulator can't fully exercise
these). → Proceed to `05-phase-polish-ai-launch.md`.

## Phase 5 — Polish + on-device AI + launch

| Task | Summary | Gate | On-device smoke |
|---|---|---|---|
| 5.1 | On-device AI weekly insight (Foundation Models): `@Generable RunInsight {summary, highlights[], suggestion}`; `InsightGenerating` protocol → real `FoundationModelsInsightService` (`SystemLanguageModel.default.availability` check → `LanguageModelSession().respond(to:generating:)`, on-device, no key/network) + `StubInsightService` (sim/screenshots) + fake; `InsightViewModel` (loaded/loading/unavailable/failed, aggregate-numbers-only input — no PII); `InsightCard` on History that **degrades to charts-only** when unavailable. | ✅ **build + 87/87 tests green** (5 insight tests: both branches stubbed, no-PII input) · card renders (screenshot via stub) · SwiftLint/SwiftFormat clean · Foundation Models API verified vs Context7 | 🔴 **CJ on-device smoke:** a real insight generates on a capable device; degrades cleanly where it can't |
| 5.2 + 5.3 | States & accessibility hardening: adversarial review across every screen → **5.2 PASS** (no dead-ends/crashes; empty/loading/error/permission/recovery all handled) and **5.3 PASS** with fixes applied: chart VoiceOver container labels + spoken value summaries (non-visual alternative), `setMilestoneAlertsEnabled` reverts when notifications denied (state consistency), recenter button 44pt tap target. | ✅ **build + 88/88 tests green** (added milestone-revert test) · SwiftLint/SwiftFormat clean · reviewer PASS | — |
| 5.4 | Test coverage assessment: **88 tests** across all high-risk paths — tracking math (22 engine tests), persistence + crash recovery (14), permission states (8), AI degradation both branches (5), Apple Health (5), notifications/preferences (6), formatters/units (11), charts/decimation/widget (11), + 3 XCUITest flows. Full suite green via XcodeBuildMCP. | ✅ **88/88 green**; high-risk paths covered | — |
| 5.5 | Performance & privacy pass: **verified no network anywhere except MapKit tiles** (no `URLSession`/`dataTask`/`http` in app/widget/shared code); **no `try!`/force-unwraps** in app code; **no PII logging** (only `error.localizedDescription`); **no third-party deps** (first-party Apple only — no SPM packages); **no secrets/API keys** (on-device AI). Perf: route decimation (≤300 pts) for smooth map; CoreLocation accuracy/distance filtering; background checkpoint/Live-Activity pushes throttled. | ✅ privacy claim **verified** ("nothing leaves the device except map tiles"); audited + reviewer-confirmed | — |
| 5.6 | Launch & portfolio: real **app icon** (1024² no-alpha, white runner on the brand gradient — generated via AppKit), version bumped to **1.0.0**, README rewritten for the shipped app, `docs/case-study.md` fact-checked draft + `projects.ts` shape (real metrics only — frameworks, 88 tests, 100% on-device, $0; no invented numbers), `BUILD_LOG.md` complete. Tagged **v1.0.0**. | ✅ **build + 88/88 tests green** (icon compiles, v1.0.0) · SwiftLint/SwiftFormat clean | 🔴 **CJ steps:** sign with Apple ID + run on iPhone; capture screenshots / recording; TestFlight only if the $99/yr Developer Program is wanted |

---

## ✅ Project complete (v1.0.0)

**Stride is a complete, private, on-device, production-grade native iOS run
tracker with on-device Apple Intelligence.** All 24 tasks across 5 phases are
implemented and verified: **build + 88/88 tests green** via XcodeBuildMCP,
SwiftLint + SwiftFormat clean, ~25 atomic conventional commits, adversarial
review per substantive task (which caught & fixed several real bugs — phantom
distance on glitch timestamps, foreground-only crash-recovery checkpointing,
keep-awake re-arm, silent final-save loss, milestone-toggle/denied state, AA
contrast). Privacy verified: nothing leaves the device except MapKit tiles.

**🔴 Remaining = CJ on-device confirmations only** (the simulator can't exercise
these). Build everything is done; these are physical-device checks:
- **2.2 + 2.3** — real outdoor GPS run tracks accurately + survives backgrounding/lock.
- **2.4** — the live route map looks right on a real run.
- **3.2** — a finished run appears in the **Apple Health** app with route + distance.
- **4.1** — Live Activity + Dynamic Island show/update/end during a run.
- **4.2** — the home-screen widget renders + deep-links to start a run.
- **4.4** — "Start a run" works from Siri / Shortcuts.
- **5.1** — a real on-device Apple Intelligence insight generates on a capable device.
- **5.6** — sign with Apple ID, run on iPhone, capture portfolio screenshots/recording.

To run on device: pick your Apple ID + iPhone in Xcode (free provisioning
supports HealthKit, App Groups, and Live Activities) and ⌘R.

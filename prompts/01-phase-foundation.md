# Phase 1 — Foundation

**Goal:** a buildable, correct SwiftUI skeleton: scaffolded project, design
system, SwiftData store, protocol-wrapped system services, and a green
build/test loop via XcodeBuildMCP. No tracking features yet — but everything is
production-grade and testable.

Orchestration model + Definition of Done per `00-master.md`. All build/run/test
goes through **XcodeBuildMCP** (`xcodebuildmcp` skill). Read current iOS 26 docs
before using APIs.

---

### Task 1.1 — Scaffold & tooling

- **Goal:** create the SwiftUI iOS app and wire quality tooling.
- **Depends on:** none (do first).
- **Parallel agents:**
  - *Implementer A* — scaffold a SwiftUI app **via XcodeBuildMCP** named
    `Stride`; iOS 26 deployment target; Swift 6 strict concurrency; folder groups
    per `design/architecture.md`; app entry + `ModelContainer` wiring stub.
  - *Implementer B* — SwiftLint + SwiftFormat configs + a run phase / pre-commit;
    `.gitignore`; `git init` + initial commit; confirm `AGENTS.md` is present.
  - *Reviewer* — XcodeBuildMCP **build** succeeds on the iPhone 17 Pro simulator;
    SwiftLint runs clean.
- **Acceptance:** project builds + launches in the simulator (blank shell);
  SwiftLint clean; committed.
- **CJ step (optional):** run `! npx -y xcodebuildmcp@latest setup` in this folder
  to lock a default scheme/simulator.

### Task 1.2 — Design system & app shell

- **Goal:** SwiftUI design tokens + a navigable shell.
- **Depends on:** 1.1.
- **Parallel agents:**
  - *Implementer A* — color/typography tokens, spacing, light/dark support,
    Dynamic Type baseline, reusable views (stat tile, primary button, card).
  - *Implementer B* — tab/navigation structure: **Run**, **History**, **Settings**;
    empty placeholder screens; navigation state.
  - *Reviewer* — VoiceOver + Dynamic Type sanity on the shell; builds; consistent
    tokens.
- **Acceptance:** shell navigates across the three tabs; supports dark mode +
  larger text; builds green.

### Task 1.3 — SwiftData models & persistence

- **Goal:** the on-device store, exactly per `design/data-model.md`.
- **Depends on:** 1.1.
- **Parallel agents:**
  - *Implementer A* — `@Model` types: `Run`, `RoutePoint`, `Split`, `Preferences`
    with relationships (ordered, cascade) + the SI-unit fields (meters/seconds).
  - *Implementer B* — `ModelContainer` setup, a persistence/query service, and a
    seed/demo helper for dev; unit tests for relationships + a sample query.
  - *Reviewer* — relationships + cascade deletes behave; queries return expected
    data; tests green.
- **Acceptance:** models persist + fetch; cascade delete works; unit-tested.

### Task 1.4 — Permissions & system abstractions

- **Goal:** protocol-wrapped, mockable system services + permission flows.
- **Depends on:** 1.1.
- **Parallel agents:**
  - *Implementer A* — `LocationProviding` protocol over `CLLocationManager`
    (authorization state, an `AsyncStream` of locations) + a fake for tests;
    Info.plist usage strings; background-location capability.
  - *Implementer B* — `HealthStore` protocol over HealthKit (authorize, save
    workout) + a fake; Info.plist health usage strings.
  - *Implementer C* — permission request + denied/restricted UI states (a small
    reusable "permission needed" view with a Settings deep-link).
  - *Reviewer* — both services are swappable with fakes in tests; denied states
    render; builds.
- **Acceptance:** location + health are behind protocols and mockable; all
  authorization states have a handled UI.

### Task 1.5 — Build/test harness

- **Goal:** the automated gate the rest of the build relies on.
- **Depends on:** 1.1.
- **Parallel agents:**
  - *Implementer A* — XCTest target + a sample unit test; ensure
    XcodeBuildMCP **test** runs them green.
  - *Implementer B* — XCUITest target + a launch smoke test; add a **GPX route
    fixture** for simulated-run UI tests; document how to feed it via
    XcodeBuildMCP simulator location.
  - *Implementer C* — (optional) a GitHub Actions macOS workflow running build +
    test; note the **local XcodeBuildMCP gate is primary**.
  - *Reviewer* — full build + unit + UI test green via XcodeBuildMCP.
- **Acceptance:** `build` + `test` green through XcodeBuildMCP; GPX fixture
  usable; SwiftLint clean.

---

**Phase 1 exit criteria:** project builds + launches in the simulator; SwiftData
persists; system services mockable; build/test/UI gate green via XcodeBuildMCP;
`BUILD_LOG.md` started. Proceed to `02-phase-tracking.md`.

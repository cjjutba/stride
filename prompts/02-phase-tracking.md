# Phase 2 — Core tracking (the heart)

**Goal:** track a run end to end — live GPS, live stats, and a live route on the
map — built on a fully unit-tested session engine. After this phase Stride can
record a run (saving comes in Phase 3).

Orchestration model + Definition of Done per `00-master.md`. Build the engine
first (pure, testable), then integrate the real system framework.

⚠️ **Several tasks need a CJ on-device smoke** (GPS accuracy, background, screen-
lock) — flagged below. The simulator (GPX replay) covers logic, not real GPS.

---

### Task 2.1 — RunSessionStore (TDD, pure logic)

- **Goal:** an `@Observable` engine that, fed a stream of locations, produces
  everything a live run needs — with **no dependency on CoreLocation** (uses the
  `LocationProviding` protocol), so it's fully unit-tested.
- **Depends on:** Phase 1 (1.3, 1.4).
- **Parallel agents:**
  - *Implementer A* (test-first) — distance accumulation (Haversine between
    fixes, accuracy-filtered), elapsed + **moving** time (exclude pauses),
    current + average pace; fed scripted location sequences.
  - *Implementer B* (test-first) — the state machine (idle → active → paused →
    active → stopped) and **split** computation (per km / mile) honoring the
    unit preference.
  - *Reviewer* — feed adversarial sequences (GPS jitter, paused gaps, zero
    movement, unit switch) and confirm correctness; no force-unwraps.
- **Acceptance:** the engine is correct under jittery/edge sequences and **fully
  unit-tested** with a fake location stream; pace/distance/splits verified.

### Task 2.2 — Live location integration

- **Goal:** the real `CLLocationManager` driving the engine in the background.
- **Depends on:** 2.1.
- **Parallel agents:**
  - *Implementer A* — `LocationManager: LocationProviding`: request **"always"**
    authorization, background location updates, accuracy/distance filtering,
    automatic-pause heuristics.
  - *Implementer B* — wire it to `RunSessionStore`; ensure tracking continues
    when backgrounded / screen-locked (background modes).
  - *Reviewer* — verify in the simulator with the **GPX fixture**: distance/pace
    update live; authorization flow correct.
- **Acceptance (+ CJ on-device smoke):** simulator GPX run updates live; **CJ
  confirms a real outdoor run tracks accurately and survives backgrounding /
  lock.**

### Task 2.3 — Live run UI

- **Goal:** the run screen — start / pause / resume / stop and big, legible live
  stats.
- **Depends on:** 2.1.
- **Parallel agents:**
  - *Implementer A* — controls + state transitions (confirm-stop), haptics.
  - *Implementer B* — live stats layout (time / distance / pace) with large
    Dynamic-Type-friendly typography; keep-awake during a run.
  - *Reviewer* — a11y (VoiceOver reads live stats sensibly via live regions);
    state transitions; builds + UI test.
- **Acceptance:** a full start→pause→resume→stop cycle works with clear, accessible
  live stats.

### Task 2.4 — Live map

- **Goal:** the route drawing on a map as you run.
- **Depends on:** 2.1, 2.3.
- **Parallel agents:**
  - *Implementer A* — SwiftUI `Map` with a `MapPolyline` following the route;
    user-location marker; recenter control.
  - *Implementer B* — performance with hundreds of points (decimate for render);
    smooth updates.
  - *Reviewer* — no jank with a long GPX route; recenter works; **note:** map
    tiles need network (the one allowed network use).
- **Acceptance (+ CJ on-device smoke):** route renders live and smoothly;
  **CJ confirms the map looks right on a real run.**

---

**Phase 2 exit criteria:** Stride records a run with live stats + live map, on a
unit-tested engine; CJ has confirmed a real outdoor run; gate green;
`BUILD_LOG.md` updated. Proceed to `03-phase-history-health.md`.

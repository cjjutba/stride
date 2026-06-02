# Phase 3 — History & Health

**Goal:** runs persist locally and to Apple Health, and you can browse and
understand your history with detail views and charts. After this phase Stride is
a complete, usable run tracker (the ship-it milestone, v1).

Orchestration model + Definition of Done per `00-master.md`.

⚠️ Apple Health writing needs a **CJ on-device smoke** (flagged).

---

### Task 3.1 — Persist a completed run

- **Goal:** on stop, save the `Run` + its `RoutePoint`s + `Split`s to SwiftData,
  reliably.
- **Depends on:** Phase 2, 1.3.
- **Parallel agents:**
  - *Implementer A* — save flow (batch-insert route points per the perf note in
    `data-model.md`); compute + persist summary fields (avg pace, distance).
  - *Implementer B* — **in-progress-run recovery**: periodically checkpoint an
    active run so a crash/force-quit doesn't lose it; restore on next launch.
  - *Reviewer* — saved run reloads with full route + splits; recovery works after
    a simulated kill; no data loss.
- **Acceptance:** completed runs persist fully; an interrupted run is recoverable.

### Task 3.2 — Apple Health sync

- **Goal:** write each run to Apple Health as an `HKWorkout` with route + metrics.
- **Depends on:** 3.1, 1.4 (`HealthStore`).
- **Parallel agents:**
  - *Implementer A* — authorization flow + write `HKWorkout` (.running) with
    distance + active energy + `HKWorkoutRoute` from the GPS points; store the
    workout UUID on `Run`.
  - *Implementer B* — denied/partial-authorization handling; don't block the app
    if Health is unavailable.
  - *Reviewer* — verify with the `HealthStore` fake in tests; check the write
    path + UUID linkage.
- **Acceptance (+ CJ on-device smoke):** tests pass with the fake; **CJ confirms a
  run appears in the Apple Health app** with route + distance.

### Task 3.3 — History list

- **Goal:** browse past runs.
- **Depends on:** 3.1.
- **Parallel agents:** *Implementer A* — `@Query` list of completed runs (summary
  rows: date, distance, pace, duration) + empty state + delete-with-confirm;
  *Reviewer* — states, a11y, UI test (record→appears→delete).
- **Acceptance:** history lists runs with a clean empty state; delete works.

### Task 3.4 — Run detail

- **Goal:** the full record of one run.
- **Depends on:** 3.1, 3.3.
- **Parallel agents:** *Implementer A* — static route map + summary stats;
  *Implementer B* — splits table; *Reviewer* — matches saved data; a11y; builds.
- **Acceptance:** detail shows the route, stats, and per-split breakdown accurately.

### Task 3.5 — Charts

- **Goal:** trends with Swift Charts.
- **Depends on:** 3.1.
- **Parallel agents:** *Implementer A* — weekly mileage bars; *Implementer B* —
  pace-trend line over time + period selector; *Reviewer* — numbers reconcile
  with history; **accessible** (audio graph / table fallback); builds.
- **Acceptance:** charts reconcile with the data and are accessible.

---

**Phase 3 exit criteria (= v1 ship-it):** a complete tracker — record, persist,
sync to Health, browse, and chart runs; CJ has confirmed Health sync on-device;
gate green; `BUILD_LOG.md` updated. Proceed to `04-phase-flair.md`.

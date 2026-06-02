# Phase 5 — Polish + on-device AI + launch

**Goal:** add the on-device Apple Intelligence insight, harden the app to
production quality (states, accessibility, tests, privacy), and ship it to CJ's
device + the portfolio.

Orchestration model + Definition of Done per `00-master.md`.

⚠️ Apple Intelligence needs a capable device + the feature enabled — the AI task
needs a **CJ on-device smoke**.

---

### Task 5.1 — On-device AI weekly insight (Apple Intelligence)

- **Goal:** a plain-language weekly insight + suggestion, generated **on-device**
  by the **Foundation Models** framework — no key, no network.
- **Depends on:** Phase 3 (data + charts).
- **Parallel agents:**
  - *Researcher* — confirm the current Foundation Models API (`SystemLanguageModel`,
    `LanguageModelSession`, `@Generable`/`@Guide`, availability) via Apple docs.
  - *Implementer A* — `InsightService` behind a protocol: **availability check**
    first; build a `LanguageModelSession`; feed the week's aggregates; return a
    `@Generable` struct `{ summary, highlights[], suggestion }`.
  - *Implementer B* — the insight card on History/Overview; **graceful
    degradation** to charts-only when Apple Intelligence is unavailable; loading
    state.
  - *Reviewer* — unit-test **both** branches with availability stubbed (generated
    + degraded); no network call is made; no PII leaves the device.
- **Acceptance (+ CJ on-device smoke):** tests pass for both branches; **CJ
  confirms** a real on-device insight generates on a capable device, and the app
  degrades cleanly where it can't.

### Task 5.2 — States & error/permission hardening

- **Goal:** no dead ends anywhere.
- **Parallel agents:** one implementer per area (Run / History / Detail / Charts
  / Settings) auditing empty / loading / error / permission-denied + in-progress
  recovery; *Reviewer* — force each failure path (location denied, health denied,
  no runs, AI unavailable, crash mid-run) → graceful state.
- **Acceptance:** every screen handles its empty/error/permission states; mid-run
  recovery works.

### Task 5.3 — Accessibility

- **Goal:** WCAG-equivalent native a11y.
- **Parallel agents:** *Implementer A* — VoiceOver labels + live regions for live
  stats; *Implementer B* — Dynamic Type to the largest sizes, contrast, reduced
  motion, chart audio-graph/table alternatives; *Reviewer* — VoiceOver pass on
  every screen.
- **Acceptance:** fully usable with VoiceOver + large Dynamic Type; charts
  accessible.

### Task 5.4 — Test coverage completion

- **Goal:** protect the critical paths against regression.
- **Parallel agents:** *Implementer A* — XCTest for engine/units/insight branches;
  *Implementer B* — XCUITest for the headline flow (start → GPX run → stop →
  history → detail → chart); *Reviewer* — assess coverage of high-risk paths
  (tracking math, persistence/recovery, permission states, AI degradation).
- **Acceptance:** high-risk paths covered; full suite green via XcodeBuildMCP.

### Task 5.5 — Performance & privacy pass

- **Goal:** smooth, battery-aware, and provably private.
- **Parallel agents:**
  - *Implementer A* (perf) — route render perf (decimation), battery (tune
    location accuracy/distance filter), no main-thread stalls.
  - *Implementer B* (privacy) — **verify no network calls except MapKit tiles**
    (audit URLSession usage; confirm AI + data are on-device); no force-unwraps;
    run the `security-review` skill over the codebase.
  - *Reviewer* — independent re-check of both.
- **Acceptance:** smooth on long runs; battery reasonable; **the "nothing leaves
  the device except map tiles" claim is verified**; no force-unwraps in critical
  paths.

### Task 5.6 — Launch & portfolio capture

- **Goal:** ship to CJ's device and capture the portfolio assets.
- **Parallel agents:**
  - *Implementer A* — app icon + launch screen + final visual polish.
  - *Implementer B* — README (setup, run, architecture), `BUILD_LOG.md` complete;
    a fact-checked case-study draft for cjjutba.com `projects.ts` (tagline,
    summary, highlights, **real** metrics — frameworks used, "100% on-device +
    private", on-device AI; no invented numbers).
  - *Reviewer* — fact-check every claim against the build.
- **CJ steps:** sign with your Apple ID + run on your iPhone; capture
  screenshots / a screen recording (Live Activity + a real run look great);
  TestFlight only if you want the $99/yr Developer Program.
- **Acceptance:** runs on CJ's device; portfolio assets + case-study draft ready;
  tag `v1.0.0`.

---

**Project exit criteria:** Stride is a complete, private, on-device, production-
grade native iOS run tracker with on-device Apple Intelligence — running on CJ's
iPhone, with portfolio assets captured. Your first shipped native iOS app.

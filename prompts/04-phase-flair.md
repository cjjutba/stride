# Phase 4 — Modern iOS flair

**Goal:** the distinctly-modern-iOS features that make Stride a standout
portfolio piece — a Live Activity on the lock screen + Dynamic Island, a
home-screen widget, and notifications.

Orchestration model + Definition of Done per `00-master.md`.

⚠️ Live Activities / Dynamic Island **do not fully work in the simulator** — each
of these tasks needs a **CJ on-device smoke**.

---

### Task 4.1 — Live Activity + Dynamic Island

- **Goal:** show the live run (time / distance / pace) on the lock screen and in
  the Dynamic Island while tracking.
- **Depends on:** Phase 2 (RunSessionStore), Phase 1.
- **Parallel agents:**
  - *Implementer A* — add a **Widget Extension** target (via XcodeBuildMCP);
    define the ActivityKit attributes + content state for a run.
  - *Implementer B* — lock-screen Live Activity layout + the three Dynamic Island
    presentations (compact / minimal / expanded).
  - *Implementer C* — start / update (throttled) / end the activity from
    `RunSessionStore`; handle the user ending the run from the activity.
  - *Reviewer* — builds; content updates wired; checks update frequency/battery.
- **Acceptance (+ CJ on-device smoke):** **CJ confirms** the Live Activity shows
  and updates on the lock screen and Dynamic Island during a run, and ends
  correctly.

### Task 4.2 — Home-screen widget

- **Goal:** a WidgetKit widget for weekly stats and a quick "start a run".
- **Depends on:** 4.1 (shares the extension), Phase 3 (data).
- **Parallel agents:** *Implementer A* — timeline provider reading weekly
  aggregates from the shared store (App Group); small/medium widget layouts;
  *Implementer B* — a "start run" deep link into the app; *Reviewer* — widget
  renders with real data; a11y; builds.
- **Acceptance (+ CJ on-device smoke):** widget shows weekly stats and deep-links
  to start a run; **CJ confirms on a real home screen.**

### Task 4.3 — Notifications

- **Goal:** local notifications — run reminders (from `Preferences`) and optional
  milestone alerts during a run (e.g. each km).
- **Depends on:** Phase 1, Phase 2.
- **Parallel agents:** *Implementer A* — authorization + scheduling reminders +
  Settings UI; *Implementer B* — in-run milestone notifications (respect a
  setting); *Reviewer* — permission states handled; no spam; builds.
- **Acceptance:** reminders schedule and fire; milestone alerts are opt-in and
  correct.

### (Optional) Task 4.4 — App Intents / Siri

- **Goal:** expose "Start a run" as an App Intent for Siri / Shortcuts (an
  on-platform AI touch).
- **Parallel agents:** *Implementer A* — an App Intent that starts tracking;
  *Reviewer* — runs from Shortcuts; builds.
- **Acceptance (+ CJ on-device smoke):** "Start a run" works from Shortcuts/Siri.

---

**Phase 4 exit criteria:** Live Activity + Dynamic Island, widget, and
notifications work and are confirmed on-device by CJ; gate green; `BUILD_LOG.md`
updated. Proceed to `05-phase-polish-ai-launch.md`.

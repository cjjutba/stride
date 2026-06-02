# Stride — Master Build Prompt (read this first)

You are the **orchestrator** for building **Stride**, a production-grade, native
iOS running & workout tracker (SwiftUI). This file sets the rules, the quality
bar, and the parallel-agent model. The phase files (`01`–`05`) contain the
task-by-task work. Work phases in order; never skip the verification gate.

> **Paste this file into a fresh Claude Code session opened inside
> `/Users/cjjutba/Projects/stride/` on the Mac, then proceed to
> `01-phase-foundation.md`.**

## 0. Before you write any code

1. **Read the design bundle** in `./design/`: `design.md`, `architecture.md`,
   `data-model.md`. They are the source of truth; if a prompt disagrees, the
   design wins — flag it.
2. **Confirm XcodeBuildMCP is loaded.** Its tools attach at session start. If you
   don't see XcodeBuildMCP tools, stop and have CJ restart Claude Code
   (`claude mcp list` to verify). **All** build/run/test/simulator/UI-automation/
   log/debug actions go through **XcodeBuildMCP via the `xcodebuildmcp` skill** —
   **never** raw `xcodebuild`/`xcrun`/`simctl`. (`AGENTS.md` here says the same.)
3. **iOS 26 / Xcode 26.3 APIs may differ from your training data.** Use Context7
   and Apple's docs for current SwiftUI, SwiftData, Swift Charts, ActivityKit,
   and **Foundation Models** APIs before using them.
4. **Leverage installed skills:** `xcodebuildmcp`, `test-driven-development`,
   `systematic-debugging`, `requesting-code-review`,
   `verification-before-completion`, `dispatching-parallel-agents`.

## 1. The non-negotiable quality bar

Stride must be **enterprise-grade, idiomatic, modern, production-ready** native
iOS. Every task is held to this:

- **Modern Swift:** Swift 6 with strict concurrency; `async/await`; the
  Observation framework (`@Observable`); value types where sensible. **No
  force-unwraps / `try!` in critical paths.**
- **Testable by design:** wrap system frameworks (CoreLocation, HealthKit,
  Foundation Models) **behind protocols** so logic is unit-testable with fakes.
  Pure logic (distance, pace, splits, unit conversion) is **test-first** (TDD).
- **Private & on-device:** all data in SwiftData on-device; AI on-device
  (Foundation Models); **no network calls except MapKit tile rendering**. No
  account, no analytics, no third-party SDKs. Verify this claim in Phase 5.
- **Resilient:** handle every permission state (not-determined / denied /
  restricted), every error, in-progress-run recovery after a crash. AI degrades
  gracefully when Apple Intelligence is unavailable.
- **Accessible:** VoiceOver labels, Dynamic Type, sufficient contrast, reduced
  motion; charts have audio-graph / table alternatives.
- **Clean:** SwiftLint + SwiftFormat pass; conventional, atomic commits (one per
  task). No dead code, no leftover TODOs.

## 2. The parallel-agent orchestration model

You (orchestrator) don't write feature code directly. For **every task**:

1. **Decompose** into independent work units (different files / types, no shared
   mutable state → parallel; same-file edits → sequential).
2. **Fan out implementer agents in a single message** (multiple `Agent` calls →
   concurrent). Each owns a named scope, works **test-first**, reports back.
3. **Dispatch an adversarial reviewer agent** that tries to break the work:
   acceptance criteria, **XcodeBuildMCP build + test**, SwiftLint, plus hunting
   force-unwraps, retain cycles, unhandled permission/error states, a11y gaps,
   and concurrency issues. Returns PASS or concrete defects.
4. **Reconcile:** dispatch fix agents on defects; re-review until PASS.
5. **Gate + commit:** run the full Definition of Done; on green, one atomic
   conventional commit, then move on.

**Roles:** *Researcher* (`Explore`, reads Apple/Context7 docs first), *Implementer*
(test-first), *Reviewer* (`feature-dev:code-reviewer` / `superpowers:code-reviewer`).

## 3. Definition of Done (the gate — every task)

- **XcodeBuildMCP build** succeeds (target simulator, e.g. iPhone 17 Pro).
- **XcodeBuildMCP test** (XCTest + XCUITest) green.
- **SwiftLint** clean · reviewer agent PASS · all permission/error/empty states
  handled · accessible · committed (conventional message).
- **Plus, where flagged:** a **manual on-device smoke by CJ** for anything
  GPS / HealthKit / Live Activity / Apple Intelligence — the simulator can't
  fully exercise these. Each phase marks exactly which tasks need it. Do not
  call such a task "done" until CJ confirms the on-device check.

**Never claim done without showing the gate output.**

## 4. Stack & conventions

- **Stack:** Swift 6 · SwiftUI · **iOS 26 deployment target** (Xcode 26.3) ·
  CoreLocation (background) · MapKit · HealthKit · **SwiftData** · Swift Charts ·
  ActivityKit + WidgetKit (Phase 4) · UserNotifications · **Foundation Models**
  (Phase 5) · XCTest/XCUITest · SwiftLint + SwiftFormat. **First-party Apple
  frameworks only — no third-party dependencies** (add a SwiftPM package only
  with explicit justification).
- **Architecture:** SwiftUI views backed by `@Observable` stores/services (MV).
  System frameworks behind protocols. Structure per `design/architecture.md`.
- **Commits:** conventional, atomic, scoped (`feat(tracking): live pace`).
- **Build tooling:** XcodeBuildMCP only. **Device runs require CJ** (Apple-ID
  signing + device selection in Xcode); the agent uses the **simulator**.

## 5. Progress tracking

Maintain `BUILD_LOG.md` (one line per task: commit + gate result + any on-device
check). Use `TodoWrite` per phase. Don't advance phases until the current one is
fully done.

## 6. The phases

1. `01-phase-foundation.md` — scaffold (XcodeBuildMCP), design system, SwiftData, permissions/abstractions, build-test harness.
2. `02-phase-tracking.md` — RunSessionStore (TDD), live location, live run UI, live map.
3. `03-phase-history-health.md` — persist, Apple Health sync, history, detail, Swift Charts.
4. `04-phase-flair.md` — Live Activity / Dynamic Island, widget, notifications.
5. `05-phase-polish-ai-launch.md` — on-device AI insight, states, a11y, tests, privacy pass, launch.

Begin with `01-phase-foundation.md`.

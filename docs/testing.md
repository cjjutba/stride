# Stride — Testing & the build gate

## The gate (authoritative, local)

Every task must pass this before it's committed (per `prompts/00-master.md`):

- **Build** — XcodeBuildMCP `build_sim` on the iPhone 17 Pro simulator (iOS 26.2).
- **Test** — XcodeBuildMCP `test_sim` runs XCTest (unit) + XCUITest (UI) green.
- **Lint** — `swiftlint lint` and `swiftformat --lint .` clean.

All build / run / test / UI-automation goes through **XcodeBuildMCP** (the
`xcodebuildmcp` skill) — never raw `xcodebuild` / `xcrun` / `simctl`. The one
exception is CI (`.github/workflows/ci.yml`), which runs on a GitHub macOS runner
where MCP isn't available; that workflow is a secondary net, and the local
XcodeBuildMCP gate is primary.

The project is generated from `project.yml` via XcodeGen, so after pulling run:

```bash
xcodegen generate
```

## Test layout

- `StrideTests/` — XCTest unit tests (tracking math, units, persistence, the
  permission abstractions, GPX fixture).
- `StrideTests/Support/` — test doubles (`FakeLocationProvider`, `FakeHealthStore`)
  and helpers (`GPXRoute` parser). Not shipped in the app.
- `StrideTests/Fixtures/` — test data, incl. `run-route.gpx`.
- `StrideUITests/` — XCUITest UI flow tests.

## Simulated GPS runs (the GPX fixture)

Real outdoor GPS accuracy is CJ's job on-device. For headless logic/UI testing
the simulator replays `StrideTests/Fixtures/run-route.gpx` (20 timestamped track
points around Rizal Park, Manila).

**How it's fed (planned, wired in Phase 2.2):** the app reads a launch argument
(e.g. `-StrideUITestGPXFixture run-route`) and, in that mode, builds a *replay*
`LocationProviding` that emits the fixture's fixes through the same protocol the
real `CLLocationManager` wrapper uses. This keeps simulated-run UI tests
deterministic and fully headless — no dependency on the simulator's own location
simulation (which is flaky in CI and not exposed by the enabled MCP tools).

`GPXRoute.points(resource:in:)` parses the fixture; `GPXFixtureTests` proves it
loads. The same parser feeds the Phase 2.2 replay provider.

**Manual interactive runs:** in Xcode you can also use *Debug ▸ Simulate
Location* (or add the GPX to the scheme) to play a route through the live
`CLLocationManager` on the simulator.

## On-device smokes (CJ only)

The simulator can't fully exercise GPS accuracy, background/lock behavior, Apple
Health writes, Live Activities / Dynamic Island, or Apple Intelligence. Tasks
needing an on-device confirmation are flagged in `BUILD_LOG.md`; those aren't
"done" until CJ verifies them on his iPhone.

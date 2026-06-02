# Stride — Data Model

**Date:** 2026-06-02
**Status:** Draft for approval.
**Store:** **SwiftData** (local, on-device). No server. Apple Health holds the
canonical workout copy in addition to this store.

All distances are stored in **meters** and all durations in **seconds**
(SI base units); the UI converts to km/mi via `Measurement` per the user's
preference. No money here, but precision still matters — use `Double` with SI
units and convert only at the presentation edge.

## @Model types

### Run
| property | type | notes |
|---|---|---|
| id | UUID | |
| startedAt | Date | |
| endedAt | Date? | nil while in progress |
| distanceMeters | Double | accumulated |
| durationSeconds | Double | moving time (excludes pauses) |
| averagePaceSecPerKm | Double | derived, stored for fast history reads |
| elevationGainMeters | Double? | optional |
| activeCalories | Double? | from Health, optional |
| source | enum `RunSource` (`tracked`,`manual`) | default `tracked` |
| notes | String? | |
| healthKitWorkoutUUID | UUID? | link to the saved HKWorkout |
| route | [RoutePoint] | relationship (ordered) |
| splits | [Split] | relationship (ordered) |
| createdAt | Date | |

### RoutePoint
| property | type | notes |
|---|---|---|
| id | UUID | |
| run | Run | inverse relationship |
| latitude | Double | |
| longitude | Double | |
| altitudeMeters | Double? | |
| timestamp | Date | |
| speedMetersPerSec | Double? | |
| horizontalAccuracy | Double? | for filtering noisy fixes |

> **Perf note:** a run can hold hundreds of points. Model `RoutePoint` as a
> proper related `@Model` (teaches SwiftData relationships) but **batch inserts**
> on save and fetch route points lazily for the detail map. If profiling shows
> overhead, the fallback is to store the route as an encoded `[Coordinate]` blob
> on `Run`; the build playbook calls this out as a measured decision, not a guess.

### Split
| property | type | notes |
|---|---|---|
| id | UUID | |
| run | Run | inverse relationship |
| index | Int | 1-based km (or mile) number |
| distanceMeters | Double | usually 1000 m (or 1609.34) |
| durationSeconds | Double | time for this split |
| paceSecPerKm | Double | derived |

### Preferences (single row)
| property | type | notes |
|---|---|---|
| id | UUID | |
| distanceUnit | enum (`kilometers`,`miles`) | default by locale |
| reminderEnabled | Bool | local notification |
| reminderTime | Date? | |

> **No AI key anywhere.** Phase 5 uses Apple's **on-device** Foundation Models
> (Apple Intelligence), so there's no API key, no network, and nothing to store.
> All data stays on-device — that's the whole point.

## Relationships

- `Run` 1—* `RoutePoint` (ordered, cascade delete).
- `Run` 1—* `Split` (ordered, cascade delete).
- `Preferences` is a singleton-style row.

## Queries (typical)

- History list: `@Query(sort: \Run.startedAt, order: .reverse)` filtered to
  completed runs (`endedAt != nil`).
- Weekly charts: fetch runs in a date range, aggregate distance per day/week.
- Detail: load one `Run` with its route + splits.

## Apple Health mapping

On run completion, `HealthKitManager` writes an `HKWorkout` (`.running`) with:
total distance (`HKQuantityType` distanceWalkingRunning), active energy, start/
end dates, and an `HKWorkoutRoute` built from the `RoutePoint`s. The returned
workout UUID is stored on `Run.healthKitWorkoutUUID` for reference.

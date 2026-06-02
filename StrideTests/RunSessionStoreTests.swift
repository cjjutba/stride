import CoreLocation
@testable import Stride
import XCTest

/// Unit tests for the live-run engine, fed scripted location sequences and a
/// controllable clock. No CoreLocation manager is involved.
@MainActor
final class RunSessionStoreTests: XCTestCase {
    private func makeStore(
        unit: DistanceUnit = .kilometers,
        clock: MutableClock,
        provider: FakeLocationProvider = FakeLocationProvider(authorizationStatus: .authorizedWhenInUse)
    ) -> RunSessionStore {
        RunSessionStore(locationProvider: provider, distanceUnit: unit, now: clock.now)
    }

    private func location(
        lat: Double,
        lon: Double,
        at timestamp: TimeInterval,
        accuracy: CLLocationAccuracy = 5
    ) -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon),
            altitude: 10,
            horizontalAccuracy: accuracy,
            verticalAccuracy: 5,
            course: 0,
            speed: 3,
            timestamp: Date(timeIntervalSince1970: timestamp)
        )
    }

    // MARK: - State machine

    func testInitialStateIsIdle() {
        let store = makeStore(clock: MutableClock())
        XCTAssertEqual(store.state, .idle)
        XCTAssertEqual(store.distanceMeters, 0)
        XCTAssertNil(store.averagePaceSecPerKm)
    }

    func testStartTransitionsToActive() {
        let store = makeStore(clock: MutableClock())
        store.start()
        XCTAssertEqual(store.state, .active)
        XCTAssertNotNil(store.startedAt)
    }

    func testInvalidTransitionsAreIgnored() {
        let store = makeStore(clock: MutableClock())
        store.pause() // from idle — ignored
        XCTAssertEqual(store.state, .idle)
        store.stop() // from idle — ignored
        XCTAssertEqual(store.state, .idle)
        store.start()
        store.resume() // from active — ignored
        XCTAssertEqual(store.state, .active)
    }

    func testStopSetsEndedAtAndFinalState() {
        let clock = MutableClock()
        let store = makeStore(clock: clock)
        store.start()
        clock.advance(by: 60)
        store.stop()
        XCTAssertEqual(store.state, .stopped)
        XCTAssertNotNil(store.endedAt)
        XCTAssertEqual(store.movingDuration, 60, accuracy: 0.001)
    }

    func testRestartResetsTotals() {
        let clock = MutableClock()
        let store = makeStore(clock: clock)
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        store.ingest(location(lat: 0.001, lon: 0, at: 10))
        XCTAssertGreaterThan(store.distanceMeters, 0)
        store.stop()
        store.start()
        XCTAssertEqual(store.distanceMeters, 0)
        XCTAssertTrue(store.route.isEmpty)
        XCTAssertTrue(store.splits.isEmpty)
    }

    // MARK: - Distance

    func testAccumulatesHaversineDistance() {
        let store = makeStore(clock: MutableClock())
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        store.ingest(location(lat: 0.001, lon: 0, at: 10))
        // 0.001° latitude ≈ 111.19 m.
        XCTAssertEqual(store.distanceMeters, 111.19, accuracy: 1.0)
        XCTAssertEqual(store.route.count, 2)
    }

    func testRejectsLowAccuracyFixes() {
        let store = makeStore(clock: MutableClock())
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0, accuracy: 5))
        store.ingest(location(lat: 0.001, lon: 0, at: 10, accuracy: 100))
        XCTAssertEqual(store.distanceMeters, 0)
        XCTAssertEqual(store.route.count, 1)
    }

    func testIgnoresStationaryJitter() {
        let store = makeStore(clock: MutableClock())
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        // Jitter within < 1 m of the origin.
        store.ingest(location(lat: 0.000005, lon: 0, at: 1))
        store.ingest(location(lat: 0, lon: 0.000005, at: 2))
        store.ingest(location(lat: -0.000004, lon: 0, at: 3))
        store.ingest(location(lat: 0, lon: -0.000004, at: 4))
        XCTAssertEqual(store.distanceMeters, 0, accuracy: 0.001)
        XCTAssertEqual(store.route.count, 1, "jitter fixes should not extend the route")
    }

    func testRejectsImplausibleSpeedJump() {
        let store = makeStore(clock: MutableClock())
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        // 111 m in 1 s ≈ 111 m/s — a GPS glitch.
        store.ingest(location(lat: 0.001, lon: 0, at: 1))
        XCTAssertEqual(store.distanceMeters, 0)
    }

    // MARK: - Time & pace

    func testMovingTimeExcludesPauses() {
        let clock = MutableClock()
        let store = makeStore(clock: clock)
        store.start() // t = 0
        clock.advance(by: 30)
        store.pause() // 30 s active
        clock.advance(by: 20) // 20 s paused
        store.resume()
        clock.advance(by: 10)
        store.refresh()
        XCTAssertEqual(store.movingDuration, 40, accuracy: 0.001, "20 s of pause should be excluded")
        store.stop()
        XCTAssertEqual(store.movingDuration, 40, accuracy: 0.001)
    }

    func testAveragePace() {
        let clock = MutableClock()
        let store = makeStore(clock: clock)
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        store.ingest(location(lat: 0.0090, lon: 0, at: 80)) // ≈ 1000 m
        clock.advance(by: 300)
        store.refresh()
        XCTAssertEqual(store.distanceMeters, 1000, accuracy: 3)
        // 1000 m in 300 s → 300 s/km.
        XCTAssertEqual(store.averagePaceSecPerKm ?? 0, 300, accuracy: 2)
    }

    func testCurrentPaceOverWindow() {
        let clock = MutableClock()
        let store = makeStore(clock: clock)
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        clock.advance(by: 10)
        store.ingest(location(lat: 0.00045, lon: 0, at: 10)) // ≈ 50 m
        // 50 m in 10 s → 200 s/km.
        XCTAssertEqual(store.currentPaceSecPerKm ?? 0, 200, accuracy: 5)
    }

    // MARK: - Splits

    func testSplitsPerKilometer() {
        let clock = MutableClock()
        let store = makeStore(unit: .kilometers, clock: clock)
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        clock.advance(by: 300)
        store.ingest(location(lat: 0.0090, lon: 0, at: 300)) // ≈ 1000 m
        clock.advance(by: 330)
        store.ingest(location(lat: 0.0180, lon: 0, at: 630)) // ≈ 2000 m

        XCTAssertEqual(store.splits.count, 2)
        XCTAssertEqual(store.splits.map(\.index), [1, 2])
        XCTAssertEqual(store.splits[0].distanceMeters, 1000, accuracy: 0.001)
        XCTAssertEqual(store.splits[0].paceSecPerKm, 300, accuracy: 3)
        XCTAssertEqual(store.splits[1].paceSecPerKm, 330, accuracy: 3)
    }

    func testSplitsHonorMileUnit() {
        let clock = MutableClock()
        let store = makeStore(unit: .miles, clock: clock)
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        clock.advance(by: 400)
        store.ingest(location(lat: 0.0145, lon: 0, at: 200)) // ≈ 1612 m > 1 mile

        XCTAssertEqual(store.splits.count, 1)
        XCTAssertEqual(store.splits[0].distanceMeters, 1609.344, accuracy: 0.001)
    }

    func testRejectsOutOfOrderOrDuplicateTimestamps() {
        let store = makeStore(clock: MutableClock())
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 10))
        // Same timestamp, ~111 m away — an impossible teleport.
        store.ingest(location(lat: 0.001, lon: 0, at: 10))
        XCTAssertEqual(store.distanceMeters, 0)
        // Earlier timestamp — out of order.
        store.ingest(location(lat: 0.002, lon: 0, at: 5))
        XCTAssertEqual(store.distanceMeters, 0)
        XCTAssertEqual(store.route.count, 1, "glitch fixes must not become the new reference")
    }

    func testIngestBeforeStartIsIgnored() {
        let store = makeStore(clock: MutableClock())
        store.ingest(location(lat: 0, lon: 0, at: 0))
        XCTAssertEqual(store.distanceMeters, 0)
        XCTAssertTrue(store.route.isEmpty)
        XCTAssertEqual(store.state, .idle)
    }

    func testStopWhilePausedDoesNotAddPauseTime() {
        let clock = MutableClock()
        let store = makeStore(clock: clock)
        store.start()
        clock.advance(by: 25)
        store.pause()
        clock.advance(by: 100) // long pause before stopping
        store.stop()
        XCTAssertEqual(store.movingDuration, 25, accuracy: 0.001)
    }

    func testMultipleSplitBoundariesInOneFix() {
        let clock = MutableClock()
        let store = makeStore(unit: .kilometers, clock: clock)
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        clock.advance(by: 600)
        store.ingest(location(lat: 0.0189, lon: 0, at: 600)) // ≈ 2100 m in one fix
        XCTAssertEqual(store.splits.count, 2)
        XCTAssertEqual(store.splits.map(\.index), [1, 2])
    }

    func testPaceIsNilWhenStationary() {
        let store = makeStore(clock: MutableClock())
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        XCTAssertNil(store.averagePaceSecPerKm)
        XCTAssertNil(store.currentPaceSecPerKm)
    }

    func testSplitsUseTheUnitLockedInAtStart() {
        let clock = MutableClock()
        let store = makeStore(unit: .kilometers, clock: clock)
        store.start()
        store.distanceUnit = .miles // switch mid-run — splits must stay in km
        store.ingest(location(lat: 0, lon: 0, at: 0))
        clock.advance(by: 300)
        store.ingest(location(lat: 0.0090, lon: 0, at: 300)) // ≈ 1000 m

        XCTAssertEqual(store.splits.count, 1, "a km split should fire at 1000 m despite the unit change")
        XCTAssertEqual(store.splits[0].distanceMeters, 1000, accuracy: 0.001)
    }

    func testResumeDoesNotCountPausedGapDistance() {
        let clock = MutableClock()
        let store = makeStore(clock: clock)
        store.start()
        store.ingest(location(lat: 0, lon: 0, at: 0))
        store.pause()
        store.resume()
        // A far fix right after resume must seed a fresh reference, not bridge the gap.
        store.ingest(location(lat: 0.001, lon: 0, at: 100))
        XCTAssertEqual(store.distanceMeters, 0, "the paused gap must not be counted")
        store.ingest(location(lat: 0.0011, lon: 0, at: 110)) // ≈ 11 m further
        XCTAssertEqual(store.distanceMeters, 11.1, accuracy: 1.0)
    }

    // MARK: - Stream wiring

    func testConsumesLocationsFromTheProviderStream() async {
        let provider = FakeLocationProvider(authorizationStatus: .authorizedWhenInUse)
        let store = makeStore(clock: MutableClock(), provider: provider)
        store.start()
        provider.emit(location(lat: 0, lon: 0, at: 0))
        provider.emit(location(lat: 0.001, lon: 0, at: 10))

        // Let the consuming task drain the buffered fixes.
        for _ in 0 ..< 50 where store.route.count < 2 {
            try? await Task.sleep(for: .milliseconds(10))
        }
        XCTAssertEqual(store.route.count, 2)
        XCTAssertGreaterThan(store.distanceMeters, 0)
    }
}

import CoreLocation
@testable import Stride
import SwiftData
import XCTest

/// Verifies run persistence on stop and in-progress checkpoint / recovery.
@MainActor
final class RunRecorderTests: XCTestCase {
    private func makeSession(clock: MutableClock) -> RunSessionStore {
        RunSessionStore(
            locationProvider: FakeLocationProvider(authorizationStatus: .authorizedWhenInUse),
            distanceUnit: .kilometers,
            now: clock.now
        )
    }

    private func location(lat: Double, lon: Double, at timestamp: TimeInterval) -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon),
            altitude: 10,
            horizontalAccuracy: 5,
            verticalAccuracy: 5,
            course: 0,
            speed: 3,
            timestamp: Date(timeIntervalSince1970: timestamp)
        )
    }

    func testFinishSavesCompletedRunWithRouteAndSplits() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let clock = MutableClock()
        let session = makeSession(clock: clock)
        let recorder = RunRecorder(modelContext: context)

        session.start()
        session.ingest(location(lat: 0, lon: 0, at: 0))
        clock.advance(by: 300)
        session.ingest(location(lat: 0.0090, lon: 0, at: 300)) // ≈ 1000 m → 1 split
        clock.advance(by: 60)
        session.stop()

        let run = recorder.finish(session)
        XCTAssertNotNil(run?.endedAt)
        XCTAssertGreaterThan(run?.distanceMeters ?? 0, 0)
        XCTAssertEqual(run?.route.count, 2)
        XCTAssertEqual(run?.splits.count, 1)

        let completed = try PersistenceService(modelContext: context).completedRuns()
        XCTAssertEqual(completed.count, 1, "the saved run should appear in history")
        XCTAssertNil(recorder.recoverInProgressRun(), "no in-progress run remains after finishing")
    }

    func testCheckpointCreatesRecoverableInProgressRun() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let clock = MutableClock()
        let session = makeSession(clock: clock)
        let recorder = RunRecorder(modelContext: context)

        session.start()
        session.ingest(location(lat: 0, lon: 0, at: 0))
        clock.advance(by: 10)
        session.ingest(location(lat: 0.0005, lon: 0, at: 10))
        recorder.checkpoint(session)

        let inProgress = recorder.recoverInProgressRun()
        XCTAssertNotNil(inProgress)
        XCTAssertNil(inProgress?.endedAt)
        XCTAssertEqual(inProgress?.route.count, 2)
    }

    func testCheckpointAppendsOnlyNewRoutePoints() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let clock = MutableClock()
        let session = makeSession(clock: clock)
        let recorder = RunRecorder(modelContext: context)

        session.start()
        session.ingest(location(lat: 0, lon: 0, at: 0))
        session.ingest(location(lat: 0.0005, lon: 0, at: 10))
        recorder.checkpoint(session)
        session.ingest(location(lat: 0.001, lon: 0, at: 20))
        recorder.checkpoint(session)

        XCTAssertEqual(recorder.recoverInProgressRun()?.route.count, 3, "no points duplicated across checkpoints")
    }

    func testDiscardRemovesInProgressRun() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let session = makeSession(clock: MutableClock())
        let recorder = RunRecorder(modelContext: context)

        session.start()
        session.ingest(location(lat: 0, lon: 0, at: 0))
        recorder.checkpoint(session)
        XCTAssertNotNil(recorder.recoverInProgressRun())

        recorder.discardInProgressRun()
        XCTAssertNil(recorder.recoverInProgressRun())
    }

    func testRecoverResumeFinishProducesExactlyOneRun() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let clock = MutableClock()
        let recorder = RunRecorder(modelContext: context)

        // First session: run a bit and checkpoint, then simulate a crash.
        let first = makeSession(clock: clock)
        first.onCheckpoint = { recorder.checkpoint($0) }
        first.start()
        first.ingest(location(lat: 0, lon: 0, at: 0))
        clock.advance(by: 30)
        first.ingest(location(lat: 0.0005, lon: 0, at: 30))
        recorder.checkpoint(first)

        // New session recovers, resumes, and finishes.
        let recovered = try XCTUnwrap(recorder.recoverInProgressRun())
        let second = makeSession(clock: clock)
        second.restore(from: recovered)
        recorder.adopt(recovered)
        second.resume()
        clock.advance(by: 30)
        second.ingest(location(lat: 0.0010, lon: 0, at: 100))
        clock.advance(by: 10)
        second.stop()
        recorder.finish(second)

        XCTAssertEqual(
            try PersistenceService(modelContext: context).completedRuns().count,
            1,
            "recover → resume → finish must not create a duplicate run"
        )
        XCTAssertNil(recorder.recoverInProgressRun())
    }

    func testCheckpointFiresFromIngestionNotAUITimer() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let recorder = RunRecorder(modelContext: context)
        let session = RunSessionStore(
            locationProvider: FakeLocationProvider(authorizationStatus: .authorizedWhenInUse),
            distanceUnit: .kilometers,
            checkpointEveryNFixes: 3,
            now: MutableClock().now
        )
        session.onCheckpoint = { recorder.checkpoint($0) }
        session.start()
        for step in 0 ..< 3 {
            session.ingest(location(lat: Double(step) * 0.0003, lon: 0, at: Double(step) * 5))
        }
        XCTAssertNotNil(
            recorder.recoverInProgressRun(),
            "ingestion should trigger a background-safe checkpoint"
        )
    }

    func testRestoreReseedsEngineToPausedWithoutDataLoss() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let run = DemoData.makeSampleRun(daysAgo: 0)
        run.endedAt = nil // simulate an interrupted run
        context.insert(run)
        try context.save()

        let session = makeSession(clock: MutableClock())
        session.restore(from: run)

        XCTAssertEqual(session.state, .paused)
        XCTAssertEqual(session.distanceMeters, run.distanceMeters, accuracy: 0.001)
        XCTAssertEqual(session.movingDuration, run.durationSeconds, accuracy: 0.001)
        XCTAssertEqual(session.route.count, run.route.count)
        XCTAssertEqual(session.splits.count, run.splits.count)
    }
}

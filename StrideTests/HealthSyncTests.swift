@testable import Stride
import SwiftData
import XCTest

/// Verifies the Apple Health save flow with a fake `HealthStore` (the real
/// `HKWorkout` write is verified on-device by CJ).
@MainActor
final class HealthSyncTests: XCTestCase {
    private func completedRun() -> Run {
        Run(
            startedAt: .now,
            endedAt: .now.addingTimeInterval(1800),
            distanceMeters: 5000,
            durationSeconds: 1800,
            averagePaceSecPerKm: 360,
            activeCalories: 320
        )
    }

    func testSyncWritesWorkoutAndStoresUUID() async throws {
        let container = try StrideModelContainer.inMemory()
        let fake = FakeHealthStore()
        let service = HealthSyncService(healthStore: fake, modelContext: container.mainContext)
        let run = completedRun()
        container.mainContext.insert(run)

        await service.sync(run)

        XCTAssertEqual(fake.savedWorkouts.count, 1)
        XCTAssertEqual(fake.savedWorkouts.first?.distanceMeters, 5000)
        XCTAssertEqual(run.healthKitWorkoutUUID, fake.nextWorkoutUUID)
        XCTAssertEqual(fake.requestAuthorizationCallCount, 1, "requests authorization when not yet determined")
    }

    func testSyncSkipsWhenHealthUnavailable() async throws {
        let container = try StrideModelContainer.inMemory()
        let fake = FakeHealthStore()
        fake.isHealthDataAvailable = false
        let service = HealthSyncService(healthStore: fake, modelContext: container.mainContext)
        let run = completedRun()
        container.mainContext.insert(run)

        await service.sync(run)

        XCTAssertTrue(fake.savedWorkouts.isEmpty)
        XCTAssertNil(run.healthKitWorkoutUUID)
    }

    func testSyncSkipsWhenAuthorizationDenied() async throws {
        let container = try StrideModelContainer.inMemory()
        let fake = FakeHealthStore()
        fake.grantsOnRequest = false
        let service = HealthSyncService(healthStore: fake, modelContext: container.mainContext)
        let run = completedRun()
        container.mainContext.insert(run)

        await service.sync(run)

        XCTAssertEqual(fake.requestAuthorizationCallCount, 1)
        XCTAssertTrue(fake.savedWorkouts.isEmpty, "no workout is written when the user denies access")
        XCTAssertNil(run.healthKitWorkoutUUID)
    }

    func testSyncIsIdempotentForAlreadySyncedRun() async throws {
        let container = try StrideModelContainer.inMemory()
        let fake = FakeHealthStore()
        fake.authorization = .authorized
        let service = HealthSyncService(healthStore: fake, modelContext: container.mainContext)
        let run = completedRun()
        run.healthKitWorkoutUUID = UUID()
        container.mainContext.insert(run)

        await service.sync(run)

        XCTAssertTrue(fake.savedWorkouts.isEmpty, "an already-synced run isn't written again")
    }

    func testSyncSkipsInProgressRun() async throws {
        let container = try StrideModelContainer.inMemory()
        let fake = FakeHealthStore()
        fake.authorization = .authorized
        let service = HealthSyncService(healthStore: fake, modelContext: container.mainContext)
        let run = Run(startedAt: .now, distanceMeters: 100, durationSeconds: 30, averagePaceSecPerKm: 300)
        container.mainContext.insert(run)

        await service.sync(run)

        XCTAssertTrue(fake.savedWorkouts.isEmpty, "an in-progress run isn't synced")
    }
}

@testable import Stride
import SwiftData
import XCTest

/// Verifies preference side effects: reminder scheduling and milestone alerts,
/// using a fake notification scheduler.
@MainActor
final class PreferencesStoreTests: XCTestCase {
    private func makeStore(_ scheduler: FakeNotificationScheduler) throws -> (PreferencesStore, ModelContainer) {
        let container = try StrideModelContainer.inMemory()
        return (PreferencesStore(modelContext: container.mainContext, scheduler: scheduler), container)
    }

    func testEnablingReminderRequestsAuthAndSchedules() async throws {
        let scheduler = FakeNotificationScheduler()
        let (store, container) = try makeStore(scheduler)
        _ = container

        await store.setReminderEnabled(true)

        XCTAssertTrue(store.reminderEnabled)
        XCTAssertTrue(scheduler.dailyReminderScheduled)
        XCTAssertEqual(scheduler.scheduledHour, 8)
        XCTAssertEqual(scheduler.requestAuthorizationCallCount, 1)
    }

    func testEnablingReminderWhenDeniedRevertsAndDoesNotSchedule() async throws {
        let scheduler = FakeNotificationScheduler()
        scheduler.grantsOnRequest = false
        let (store, container) = try makeStore(scheduler)
        _ = container

        await store.setReminderEnabled(true)

        XCTAssertFalse(scheduler.dailyReminderScheduled)
        XCTAssertFalse(store.reminderEnabled, "reverts when authorization is denied")
    }

    func testDisablingReminderCancelsIt() async throws {
        let scheduler = FakeNotificationScheduler()
        let (store, container) = try makeStore(scheduler)
        _ = container

        await store.setReminderEnabled(true)
        await store.setReminderEnabled(false)

        XCTAssertFalse(scheduler.dailyReminderScheduled)
        XCTAssertFalse(store.reminderEnabled)
    }

    func testMilestoneAlertFiresOnlyWhenEnabled() async throws {
        let scheduler = FakeNotificationScheduler()
        let (store, container) = try makeStore(scheduler)
        _ = container
        let split = SplitData(index: 1, distanceMeters: 1000, durationSeconds: 300, paceSecPerKm: 300)

        await store.notifyMilestone(for: split)
        XCTAssertTrue(scheduler.milestones.isEmpty, "no alert while disabled")

        await store.setMilestoneAlertsEnabled(true)
        await store.notifyMilestone(for: split)
        XCTAssertEqual(scheduler.milestones.count, 1)
    }

    func testSetDistanceUnitPersists() throws {
        let (store, container) = try makeStore(FakeNotificationScheduler())
        _ = container
        store.setDistanceUnit(.miles)
        XCTAssertEqual(store.distanceUnit, .miles)
    }

    func testMilestoneToggleRevertsWhenNotificationsDenied() async throws {
        let scheduler = FakeNotificationScheduler()
        scheduler.grantsOnRequest = false
        let (store, container) = try makeStore(scheduler)
        _ = container

        await store.setMilestoneAlertsEnabled(true)

        XCTAssertFalse(store.milestoneAlertsEnabled, "milestone alerts revert when notifications are denied")
    }
}

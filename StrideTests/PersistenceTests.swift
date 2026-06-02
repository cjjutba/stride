@testable import Stride
import SwiftData
import XCTest

/// Verifies the SwiftData models, relationships (ordered + cascade), and the
/// `PersistenceService` queries against an isolated in-memory store.
///
/// Each test creates and holds its own `ModelContainer` for the duration of the
/// test — a `ModelContext` does not keep its container alive on its own, so the
/// container must outlive any use of its context.
@MainActor
final class PersistenceTests: XCTestCase {
    func testRunPersistsAndRefetches() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        context.insert(Run(
            startedAt: .now,
            endedAt: .now.addingTimeInterval(1800),
            distanceMeters: 5000,
            durationSeconds: 1800,
            averagePaceSecPerKm: 360
        ))
        try context.save()

        let runs = try PersistenceService(modelContext: context).completedRuns()
        XCTAssertEqual(runs.count, 1)
        XCTAssertEqual(runs.first?.distanceMeters, 5000)
    }

    func testCompletedRunsExcludeInProgressAndSortNewestFirst() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let older = Run(
            startedAt: .now.addingTimeInterval(-3600),
            endedAt: .now.addingTimeInterval(-1800),
            distanceMeters: 3000,
            durationSeconds: 1200,
            averagePaceSecPerKm: 400
        )
        let newer = Run(
            startedAt: .now.addingTimeInterval(-600),
            endedAt: .now,
            distanceMeters: 4000,
            durationSeconds: 1500,
            averagePaceSecPerKm: 375
        )
        let inProgress = Run(startedAt: .now, distanceMeters: 100, durationSeconds: 30, averagePaceSecPerKm: 300)
        for run in [older, newer, inProgress] {
            context.insert(run)
        }
        try context.save()

        let service = PersistenceService(modelContext: context)
        let completed = try service.completedRuns()
        XCTAssertEqual(completed.count, 2)
        XCTAssertEqual(completed.map(\.distanceMeters), [4000, 3000], "newest run should sort first")
        XCTAssertEqual(try service.inProgressRun()?.distanceMeters, 100)
    }

    func testCascadeDeleteRemovesRouteAndSplits() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let run = Run(
            startedAt: .now,
            endedAt: .now,
            distanceMeters: 2000,
            durationSeconds: 900,
            averagePaceSecPerKm: 450
        )
        context.insert(run)
        run.route = [
            RoutePoint(latitude: 1, longitude: 2, timestamp: .now),
            RoutePoint(latitude: 1.1, longitude: 2.1, timestamp: .now.addingTimeInterval(60))
        ]
        run.splits = [
            Split(index: 1, distanceMeters: 1000, durationSeconds: 450, paceSecPerKm: 450),
            Split(index: 2, distanceMeters: 1000, durationSeconds: 450, paceSecPerKm: 450)
        ]
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<RoutePoint>()), 2)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Split>()), 2)

        try PersistenceService(modelContext: context).delete(run)

        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Run>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<RoutePoint>()), 0, "route points should cascade-delete")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Split>()), 0, "splits should cascade-delete")
    }

    func testOrderedRouteAndSplitsSortIndependentOfInsertionOrder() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let run = Run(startedAt: .now, endedAt: .now, distanceMeters: 0, durationSeconds: 0, averagePaceSecPerKm: 0)
        context.insert(run)
        let base = Date(timeIntervalSince1970: 1000)
        run.route = [
            RoutePoint(latitude: 0, longitude: 0, timestamp: base.addingTimeInterval(120)),
            RoutePoint(latitude: 0, longitude: 0, timestamp: base)
        ]
        run.splits = [
            Split(index: 2, distanceMeters: 1000, durationSeconds: 1, paceSecPerKm: 1),
            Split(index: 1, distanceMeters: 1000, durationSeconds: 1, paceSecPerKm: 1)
        ]
        try context.save()

        XCTAssertEqual(run.orderedRoute.map(\.timestamp), [base, base.addingTimeInterval(120)])
        XCTAssertEqual(run.orderedSplits.map(\.index), [1, 2])
    }

    func testPreferencesAreSingleton() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let service = PersistenceService(modelContext: context)
        let first = try service.preferences()
        first.distanceUnit = .miles
        try service.save()

        let second = try service.preferences()
        XCTAssertEqual(first.id, second.id)
        XCTAssertEqual(second.distanceUnit, .miles)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Preferences>()), 1)
    }

    func testRouteAndSplitsPersistAndRefetchWithTheRun() throws {
        let container = try StrideModelContainer.inMemory()
        let context = container.mainContext
        let run = DemoData.makeSampleRun(daysAgo: 0)
        context.insert(run)
        try context.save()

        // Refetch the run fresh and confirm its relationships round-tripped.
        let refetched = try XCTUnwrap(PersistenceService(modelContext: context).completedRuns().first)
        XCTAssertEqual(refetched.orderedRoute.count, 11)
        XCTAssertEqual(refetched.orderedSplits.map(\.index), [1, 2, 3, 4, 5])
        XCTAssertEqual(refetched.distanceMeters, 5000)
    }

    func testLocaleDefaultDistanceUnitIsValid() {
        XCTAssertTrue(DistanceUnit.allCases.contains(DistanceUnit.localeDefault))
    }
}

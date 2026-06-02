import Foundation
@testable import Stride
import XCTest

@MainActor
final class WeeklyStatsTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }

    /// A fixed "now": Wednesday, 2026-06-03 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_780_488_000)

    private func run(distanceMeters: Double, durationSeconds: Double, daysAgo: Int) -> Run {
        let start = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
        return Run(
            startedAt: start,
            endedAt: start.addingTimeInterval(durationSeconds),
            distanceMeters: distanceMeters,
            durationSeconds: durationSeconds,
            averagePaceSecPerKm: durationSeconds / (distanceMeters / 1000)
        )
    }

    func testProducesRequestedNumberOfWeeksOldestFirst() {
        let buckets = WeeklyStats.buckets(from: [], weeks: 4, calendar: calendar, now: now)
        XCTAssertEqual(buckets.count, 4)
        XCTAssertTrue(buckets.map(\.weekStart) == buckets.map(\.weekStart).sorted(), "weeks should be oldest first")
    }

    func testSumsDistanceWithinTheCurrentWeek() {
        // Two runs this week (0 and 2 days ago).
        let runs = [
            run(distanceMeters: 5000, durationSeconds: 1500, daysAgo: 0),
            run(distanceMeters: 3000, durationSeconds: 1000, daysAgo: 2)
        ]
        let buckets = WeeklyStats.buckets(from: runs, weeks: 4, calendar: calendar, now: now)
        let current = buckets.last
        XCTAssertEqual(current?.distanceMeters, 8000)
        XCTAssertEqual(current?.movingSeconds, 2500)
    }

    func testExcludesRunsOlderThanTheWindow() {
        let runs = [run(distanceMeters: 9000, durationSeconds: 3000, daysAgo: 60)]
        let buckets = WeeklyStats.buckets(from: runs, weeks: 4, calendar: calendar, now: now)
        XCTAssertEqual(buckets.reduce(0) { $0 + $1.distanceMeters }, 0, "a 60-day-old run is outside a 4-week window")
    }

    func testWeeklyPaceIsDistanceWeighted() {
        let runs = [run(distanceMeters: 2000, durationSeconds: 720, daysAgo: 1)] // 360 s/km
        let buckets = WeeklyStats.buckets(from: runs, weeks: 2, calendar: calendar, now: now)
        XCTAssertEqual(buckets.last?.paceSecPerKm ?? 0, 360, accuracy: 0.001)
    }

    func testEmptyWeekHasNilPace() {
        let buckets = WeeklyStats.buckets(from: [], weeks: 2, calendar: calendar, now: now)
        XCTAssertNil(buckets.first?.paceSecPerKm)
    }
}

@testable import Stride
import XCTest

final class WidgetStatsSnapshotTests: XCTestCase {
    func testSnapshotCodableRoundTrip() throws {
        let snapshot = WidgetStatsSnapshot(
            thisWeekDistanceMeters: 5000,
            thisWeekRunCount: 2,
            weeklyDistancesMeters: [1000, 2000, 3000],
            unitRawValue: DistanceUnit.kilometers.rawValue,
            updatedAt: Date(timeIntervalSince1970: 1000)
        )
        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(WidgetStatsSnapshot.self, from: data)
        XCTAssertEqual(decoded, snapshot)
        XCTAssertEqual(decoded.unit, .kilometers)
    }

    func testEmptySnapshotUsesAValidUnit() {
        XCTAssertTrue(DistanceUnit.allCases.map(\.rawValue).contains(WidgetStatsSnapshot.empty.unitRawValue))
        XCTAssertEqual(WidgetStatsSnapshot.empty.thisWeekDistanceMeters, 0)
    }
}

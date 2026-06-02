import CoreLocation
import XCTest

/// Confirms the bundled GPX run fixture loads and parses, so Phase 2's
/// simulated-run tests can replay it through a `LocationProviding`.
final class GPXFixtureTests: XCTestCase {
    func testRunRouteFixtureLoadsAndParses() throws {
        let bundle = Bundle(for: GPXFixtureTests.self)
        let points = GPXRoute.points(resource: "run-route", in: bundle)

        XCTAssertEqual(points.count, 20, "fixture should contain 20 track points")

        let first = try XCTUnwrap(points.first)
        XCTAssertEqual(first.coordinate.latitude, 14.5995, accuracy: 0.01)
        XCTAssertEqual(first.coordinate.longitude, 120.9842, accuracy: 0.01)
        XCTAssertNotNil(first.elevation)

        let times = points.compactMap(\.time)
        XCTAssertEqual(times.count, 20, "every point should have a timestamp")
        XCTAssertTrue(
            zip(times, times.dropFirst()).allSatisfy { $0 < $1 },
            "timestamps should strictly increase"
        )
        XCTAssertTrue(points.allSatisfy { $0.elevation != nil }, "every point should have elevation")
    }
}

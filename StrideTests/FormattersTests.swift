@testable import Stride
import XCTest

final class FormattersTests: XCTestCase {
    func testDurationUnderAnHour() {
        XCTAssertEqual(DurationFormatter.string(0), "0:00")
        XCTAssertEqual(DurationFormatter.string(65), "1:05")
        XCTAssertEqual(DurationFormatter.string(599), "9:59")
    }

    func testDurationOverAnHour() {
        XCTAssertEqual(DurationFormatter.string(3725), "1:02:05")
    }

    func testDistanceInKilometers() {
        XCTAssertEqual(DistanceFormatter.string(meters: 5000, unit: .kilometers), "5.00 km")
        XCTAssertEqual(DistanceFormatter.string(meters: 3210, unit: .kilometers), "3.21 km")
    }

    func testDistanceInMiles() {
        XCTAssertEqual(DistanceFormatter.string(meters: 1609.344, unit: .miles), "1.00 mi")
    }

    func testPaceInKilometers() {
        XCTAssertEqual(PaceFormatter.string(secondsPerKilometer: 300, unit: .kilometers), "5:00 /km")
        XCTAssertEqual(PaceFormatter.string(secondsPerKilometer: 324, unit: .kilometers), "5:24 /km")
    }

    func testPaceInMiles() {
        // 300 s/km × 1.609344 ≈ 482.8 s/mi → 8:03 /mi.
        XCTAssertEqual(PaceFormatter.string(secondsPerKilometer: 300, unit: .miles), "8:03 /mi")
    }

    func testPacePlaceholderWhenUnavailable() {
        XCTAssertEqual(PaceFormatter.string(secondsPerKilometer: nil, unit: .kilometers), "--:--")
        XCTAssertEqual(PaceFormatter.string(secondsPerKilometer: 0, unit: .kilometers), "--:--")
        XCTAssertEqual(PaceFormatter.string(secondsPerKilometer: .infinity, unit: .kilometers), "--:--")
        XCTAssertEqual(PaceFormatter.string(secondsPerKilometer: .nan, unit: .kilometers), "--:--")
    }

    func testDurationRoundsToNearestSecond() {
        XCTAssertEqual(DurationFormatter.string(59.6), "1:00")
    }

    func testPaceRoundingRollsOverToNextMinute() {
        XCTAssertEqual(PaceFormatter.string(secondsPerKilometer: 599.6, unit: .kilometers), "10:00 /km")
    }
}

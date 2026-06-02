import XCTest

/// Scaffold-level smoke test (Task 1.1).
///
/// Real unit tests for the tracking engine, units, and persistence arrive in
/// Task 1.5 and Phase 2. This verifies the core `Measurement`-based unit
/// conversion the app relies on — distances are stored in SI meters and
/// converted at the presentation edge (see `design/data-model.md`).
final class StrideTests: XCTestCase {
    func testMetersConvertToMiles() {
        let oneKilometer = Measurement(value: 1000, unit: UnitLength.meters)
        XCTAssertEqual(oneKilometer.converted(to: .miles).value, 0.621371, accuracy: 0.0001)
    }

    func testMetersConvertToKilometers() {
        let distance = Measurement(value: 5000, unit: UnitLength.meters)
        XCTAssertEqual(distance.converted(to: .kilometers).value, 5.0, accuracy: 0.0001)
    }
}

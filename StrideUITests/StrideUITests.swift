import XCTest

/// Scaffold-level UI launch smoke (Task 1.1).
///
/// The headline UI flow (start → simulated GPX run → stop → history → detail →
/// chart) is built out in Task 1.5 and Phase 2/3.
final class StrideUITests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    @MainActor
    func testAppLaunches() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertEqual(app.state, .runningForeground)
    }
}

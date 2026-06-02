import XCTest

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

    /// Drives a full simulated run cycle (start → pause → resume → stop) using
    /// the replay location provider, so no real GPS or permission prompt is
    /// needed. Verifies the run UI's state transitions end to end.
    @MainActor
    func testSimulatedRunCycle() {
        let app = XCUIApplication()
        app.launchArguments.append("-StrideReplayRun")
        app.launch()

        let start = app.buttons["startRunButton"]
        XCTAssertTrue(
            start.waitForExistence(timeout: 10),
            "Start button should be visible (replay provider is pre-authorized)"
        )
        start.tap()

        let pause = app.buttons["pauseRunButton"]
        XCTAssertTrue(pause.waitForExistence(timeout: 5), "Pause should appear once the run is active")
        pause.tap()

        let resume = app.buttons["resumeRunButton"]
        XCTAssertTrue(resume.waitForExistence(timeout: 5), "Resume should appear when paused")
        resume.tap()

        let stop = app.buttons["stopRunButton"]
        XCTAssertTrue(stop.waitForExistence(timeout: 5))
        stop.tap()

        // Confirm in the action sheet.
        let endRun = app.buttons["End Run"]
        XCTAssertTrue(endRun.waitForExistence(timeout: 5))
        endRun.tap()

        XCTAssertTrue(start.waitForExistence(timeout: 5), "Controls return to Start after stopping")
    }
}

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

    /// Seeded history lists runs, opens a detail, and supports delete-with-confirm.
    @MainActor
    func testHistoryListShowsRunsAndDeletes() {
        let app = XCUIApplication()
        app.launchArguments += ["-StrideResetStore", "-StrideSeedDemo", "-StrideStartTab", "history"]
        app.launch()

        // The newest seeded run is 5.00 km; target its row (the charts card is the
        // first cell, so don't use cells.firstMatch).
        let runCell = app.cells.containing(NSPredicate(format: "label CONTAINS %@", "5.00 km")).firstMatch
        XCTAssertTrue(runCell.waitForExistence(timeout: 10), "seeded runs should appear in History")

        runCell.tap()
        XCTAssertTrue(app.staticTexts["Distance"].waitForExistence(timeout: 5), "tapping a run opens its detail")
        XCTAssertTrue(app.staticTexts["Splits"].exists, "detail shows the per-split table")
        app.navigationBars.buttons.firstMatch.tap() // back

        let rowToDelete = app.cells.containing(NSPredicate(format: "label CONTAINS %@", "5.00 km")).firstMatch
        rowToDelete.swipeLeft()
        app.buttons["Delete"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Delete Run"].waitForExistence(timeout: 5))
        app.buttons["Delete Run"].tap()
    }
}

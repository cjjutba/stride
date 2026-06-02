@testable import Stride
import XCTest

/// Verifies both insight branches with availability stubbed: generated when
/// available, gracefully degraded (unavailable) otherwise — and that the input
/// is aggregate numbers only (no PII).
@MainActor
final class InsightViewModelTests: XCTestCase {
    private func run(distanceMeters: Double) -> Run {
        Run(
            startedAt: .now,
            endedAt: .now.addingTimeInterval(1800),
            distanceMeters: distanceMeters,
            durationSeconds: 1800,
            averagePaceSecPerKm: 360
        )
    }

    func testLoadsInsightWhenAvailable() async {
        let fake = FakeInsightService()
        let viewModel = InsightViewModel(service: fake)
        await viewModel.load(runs: [run(distanceMeters: 5000)], unit: .kilometers)
        XCTAssertEqual(viewModel.state, .loaded(fake.insight))
    }

    func testDegradesWhenServiceUnavailable() async {
        let fake = FakeInsightService()
        fake.available = false
        let viewModel = InsightViewModel(service: fake)
        await viewModel.load(runs: [run(distanceMeters: 5000)], unit: .kilometers)
        XCTAssertEqual(viewModel.state, .unavailable)
    }

    func testUnavailableWhenNoRunsThisWeek() async {
        let viewModel = InsightViewModel(service: FakeInsightService())
        await viewModel.load(runs: [], unit: .kilometers)
        XCTAssertEqual(viewModel.state, .unavailable)
    }

    func testFailedStateOnError() async {
        struct GenError: Error {}
        let fake = FakeInsightService()
        fake.error = GenError()
        let viewModel = InsightViewModel(service: fake)
        await viewModel.load(runs: [run(distanceMeters: 5000)], unit: .kilometers)
        XCTAssertEqual(viewModel.state, .failed)
    }

    func testInputIsAggregateNumbersOnly() {
        let runs = [run(distanceMeters: 5000), run(distanceMeters: 8000)]
        let input = InsightViewModel.buildInput(runs: runs, unit: .kilometers)
        XCTAssertEqual(input.thisWeekRunCount, 2)
        XCTAssertEqual(input.thisWeekDistance, 13.0, accuracy: 0.01)
        XCTAssertEqual(input.longestRunDistance, 8.0, accuracy: 0.01)
        XCTAssertEqual(input.unit, .kilometers)
    }
}

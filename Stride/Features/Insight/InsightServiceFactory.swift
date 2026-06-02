import Foundation

/// A canned insight generator for the simulator / screenshots, where Apple
/// Intelligence is unavailable. Selected with the `-StrideFakeInsight` launch arg.
@MainActor
final class StubInsightService: InsightGenerating {
    var isAvailable: Bool {
        true
    }

    func generateInsight(for input: WeeklyInsightInput) async throws -> RunInsight {
        try? await Task.sleep(for: .milliseconds(300)) // simulate generation latency
        let unit = input.unit.abbreviation
        return RunInsight(
            summary: "Strong week — you covered "
                + "\(String(format: "%.1f", input.thisWeekDistance)) \(unit) across \(input.thisWeekRunCount) runs.",
            highlights: [
                "Consistent effort",
                "Longest run \(String(format: "%.1f", input.longestRunDistance)) \(unit)"
            ],
            suggestion: "Add one easy recovery run next week to build your base."
        )
    }
}

enum InsightServiceFactory {
    @MainActor
    static func make() -> InsightGenerating {
        if ProcessInfo.processInfo.arguments.contains("-StrideFakeInsight") {
            return StubInsightService()
        }
        return FoundationModelsInsightService()
    }
}

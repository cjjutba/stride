import Foundation
@testable import Stride

/// Scriptable test double for `InsightGenerating`.
@MainActor
final class FakeInsightService: InsightGenerating {
    var available = true
    var error: Error?
    var insight = RunInsight(summary: "Nice week", highlights: ["3 runs", "12 km"], suggestion: "Keep it up")
    private(set) var lastInput: WeeklyInsightInput?

    var isAvailable: Bool {
        available
    }

    func generateInsight(for input: WeeklyInsightInput) async throws -> RunInsight {
        lastInput = input
        if let error { throw error }
        return insight
    }
}

import Foundation
import FoundationModels

/// The real on-device insight generator, using Apple's Foundation Models. Runs
/// entirely on device — no network, no API key. Availability-checked; the UI
/// degrades to charts-only when Apple Intelligence isn't available.
@MainActor
final class FoundationModelsInsightService: InsightGenerating {
    private let model = SystemLanguageModel.default

    var isAvailable: Bool {
        if case .available = model.availability { return true }
        return false
    }

    func generateInsight(for input: WeeklyInsightInput) async throws -> RunInsight {
        let session = LanguageModelSession()
        let response = try await session.respond(to: Self.prompt(for: input), generating: RunInsight.self)
        return response.content
    }

    private static func prompt(for input: WeeklyInsightInput) -> String {
        let unit = input.unit.abbreviation
        var lines = [
            "You are a concise, encouraging running coach. Use ONLY the numbers below;"
                + " never invent data. Be positive, specific, and brief.",
            "",
            "Distance this week: \(format(input.thisWeekDistance)) \(unit) across \(input.thisWeekRunCount) run(s).",
            "Distance last week: \(format(input.lastWeekDistance)) \(unit).",
            "Longest run this week: \(format(input.longestRunDistance)) \(unit)."
        ]
        if let pace = input.averagePaceSecPerKm {
            lines.append("Average pace: \(PaceFormatter.string(secondsPerKilometer: pace, unit: input.unit)).")
        }
        return lines.joined(separator: "\n")
    }

    private static func format(_ value: Double) -> String {
        String(format: "%.1f", value)
    }
}

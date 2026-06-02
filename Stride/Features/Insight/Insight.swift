import FoundationModels

/// The structured weekly insight produced on-device by Apple Intelligence.
@Generable
struct RunInsight: Equatable {
    @Guide(description: "A friendly one or two sentence summary of the week's running.")
    var summary: String
    @Guide(description: "Two or three brief highlight phrases about the week.")
    var highlights: [String]
    @Guide(description: "One specific, encouraging suggestion for next week.")
    var suggestion: String
}

/// Aggregated, non-identifying inputs for the weekly insight (numbers only — no
/// names, dates, or locations leave the device).
struct WeeklyInsightInput: Equatable {
    let unit: DistanceUnit
    let thisWeekDistance: Double
    let thisWeekRunCount: Int
    let lastWeekDistance: Double
    let averagePaceSecPerKm: Double?
    let longestRunDistance: Double
}

/// Abstraction over the on-device insight generator so both branches (generated
/// and degraded) are unit-testable with availability stubbed.
@MainActor
protocol InsightGenerating: AnyObject {
    /// Whether Apple Intelligence is available on this device.
    var isAvailable: Bool { get }
    func generateInsight(for input: WeeklyInsightInput) async throws -> RunInsight
}

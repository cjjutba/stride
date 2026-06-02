import Foundation

/// Drives the weekly insight card: builds the (numbers-only) input, asks the
/// on-device model, and exposes loading / loaded / unavailable / failed states.
@MainActor
@Observable
final class InsightViewModel {
    enum State: Equatable {
        case unavailable
        case loading
        case loaded(RunInsight)
        case failed
    }

    private let service: InsightGenerating
    private(set) var state: State = .loading

    init(service: InsightGenerating) {
        self.service = service
    }

    func load(runs: [Run], unit: DistanceUnit, now: Date = .now) async {
        guard service.isAvailable else { state = .unavailable; return }
        let input = Self.buildInput(runs: runs, unit: unit, now: now)
        guard input.thisWeekRunCount > 0 else { state = .unavailable; return }
        state = .loading
        do {
            state = try await .loaded(service.generateInsight(for: input))
        } catch {
            state = .failed
        }
    }

    /// Builds the aggregated, non-identifying input from the runs.
    static func buildInput(runs: [Run], unit: DistanceUnit, now: Date = .now) -> WeeklyInsightInput {
        let buckets = WeeklyStats.buckets(from: runs, weeks: 2, now: now)
        let calendar = Calendar.current
        let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start
        let thisWeekRuns = runs.filter {
            calendar.dateInterval(of: .weekOfYear, for: $0.startedAt)?.start == currentWeekStart
        }
        let inUnit: (Double) -> Double = { DistanceFormatter.value(meters: $0, unit: unit) }

        return WeeklyInsightInput(
            unit: unit,
            thisWeekDistance: inUnit(buckets.last?.distanceMeters ?? 0),
            thisWeekRunCount: thisWeekRuns.count,
            lastWeekDistance: inUnit(buckets.count >= 2 ? buckets[buckets.count - 2].distanceMeters : 0),
            averagePaceSecPerKm: buckets.last?.paceSecPerKm,
            longestRunDistance: inUnit(thisWeekRuns.map(\.distanceMeters).max() ?? 0)
        )
    }
}

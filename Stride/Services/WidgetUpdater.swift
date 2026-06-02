import Foundation
import SwiftData
import WidgetKit

/// Recomputes the home-screen widget's weekly-stats snapshot from the store and
/// reloads its timelines. Called after a run is saved or deleted, and on launch.
@MainActor
enum WidgetUpdater {
    static func refresh(modelContext: ModelContext) {
        let runs = (try? PersistenceService(modelContext: modelContext).completedRuns()) ?? []
        let buckets = WeeklyStats.buckets(from: runs, weeks: 8)

        let calendar = Calendar.current
        let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: .now)?.start
        let thisWeekRunCount = runs.count(where: { run in
            calendar.dateInterval(of: .weekOfYear, for: run.startedAt)?.start == currentWeekStart
        })

        let snapshot = WidgetStatsSnapshot(
            thisWeekDistanceMeters: buckets.last?.distanceMeters ?? 0,
            thisWeekRunCount: thisWeekRunCount,
            weeklyDistancesMeters: buckets.map(\.distanceMeters),
            unitRawValue: DistanceUnit.localeDefault.rawValue,
            updatedAt: .now
        )
        WidgetStatsStore.save(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }
}

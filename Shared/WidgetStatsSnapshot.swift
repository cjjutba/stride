import Foundation

/// A small, Codable snapshot of weekly stats that the app writes to a shared App
/// Group container and the home-screen widget reads. Avoids sharing the SwiftData
/// store across processes.
struct WidgetStatsSnapshot: Codable, Hashable {
    var thisWeekDistanceMeters: Double
    var thisWeekRunCount: Int
    /// Recent weekly distances in meters, oldest first (for the medium widget).
    var weeklyDistancesMeters: [Double]
    var unitRawValue: String
    var updatedAt: Date

    var unit: DistanceUnit {
        DistanceUnit(rawValue: unitRawValue) ?? .kilometers
    }

    static let empty = WidgetStatsSnapshot(
        thisWeekDistanceMeters: 0,
        thisWeekRunCount: 0,
        weeklyDistancesMeters: [],
        unitRawValue: DistanceUnit.localeDefault.rawValue,
        updatedAt: Date(timeIntervalSince1970: 0)
    )
}

/// Reads and writes the widget snapshot in the shared App Group.
enum WidgetStatsStore {
    static let appGroup = "group.com.cjjutba.stride"
    private static let key = "weeklyStatsSnapshot"

    static func load() -> WidgetStatsSnapshot {
        guard let defaults = UserDefaults(suiteName: appGroup),
              let data = defaults.data(forKey: key),
              let snapshot = try? JSONDecoder().decode(WidgetStatsSnapshot.self, from: data)
        else { return .empty }
        return snapshot
    }

    static func save(_ snapshot: WidgetStatsSnapshot) {
        guard let defaults = UserDefaults(suiteName: appGroup),
              let data = try? JSONEncoder().encode(snapshot)
        else { return }
        defaults.set(data, forKey: key)
    }
}

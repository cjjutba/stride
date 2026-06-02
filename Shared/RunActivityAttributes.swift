import ActivityKit
import Foundation

/// ActivityKit attributes for the live run, shared between the app (which starts
/// and updates the activity) and the widget extension (which renders it).
struct RunActivityAttributes: ActivityAttributes {
    /// The frequently-changing run state shown on the lock screen / Dynamic Island.
    struct ContentState: Codable, Hashable {
        var distanceMeters: Double
        var movingDuration: TimeInterval
        var paceSecPerKm: Double?
        var isPaused: Bool
    }

    /// Static for the life of the activity.
    var startedAt: Date
    var unit: DistanceUnit
}

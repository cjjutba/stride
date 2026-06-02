import Foundation
import SwiftData

/// User preferences. Modelled as a single-row ("singleton") record; use
/// `PersistenceService.preferences()` to fetch-or-create the one instance.
@Model
final class Preferences {
    @Attribute(.unique) var id: UUID
    var distanceUnit: DistanceUnit
    /// Whether a daily run reminder is scheduled.
    var reminderEnabled: Bool
    /// Time of day for the reminder, if enabled.
    var reminderTime: Date?
    /// Whether to fire a local notification at each km/mile during a run.
    var milestoneAlertsEnabled: Bool = false

    init(
        id: UUID = UUID(),
        distanceUnit: DistanceUnit = .localeDefault,
        reminderEnabled: Bool = false,
        reminderTime: Date? = nil,
        milestoneAlertsEnabled: Bool = false
    ) {
        self.id = id
        self.distanceUnit = distanceUnit
        self.reminderEnabled = reminderEnabled
        self.reminderTime = reminderTime
        self.milestoneAlertsEnabled = milestoneAlertsEnabled
    }
}

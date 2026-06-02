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

    init(
        id: UUID = UUID(),
        distanceUnit: DistanceUnit = .localeDefault,
        reminderEnabled: Bool = false,
        reminderTime: Date? = nil
    ) {
        self.id = id
        self.distanceUnit = distanceUnit
        self.reminderEnabled = reminderEnabled
        self.reminderTime = reminderTime
    }
}

import Foundation
import UserNotifications

/// Abstraction over local notifications so reminder/milestone logic is testable
/// with a fake. The real implementation wraps `UNUserNotificationCenter`.
@MainActor
protocol NotificationScheduling: AnyObject {
    func authorizationStatus() async -> PermissionStatus
    /// Requests authorization; returns whether it was granted.
    func requestAuthorization() async -> Bool
    /// Schedules (replacing any existing) a daily repeating reminder.
    func scheduleDailyReminder(hour: Int, minute: Int) async
    func cancelDailyReminder()
    /// Fires an immediate in-run milestone notification.
    func sendMilestone(title: String, body: String) async
}

extension PermissionStatus {
    init(_ status: UNAuthorizationStatus) {
        switch status {
        case .notDetermined: self = .notDetermined
        case .denied: self = .denied
        case .authorized, .provisional, .ephemeral: self = .authorized
        @unknown default: self = .denied
        }
    }
}

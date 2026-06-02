import Foundation
import UserNotifications

/// The real `NotificationScheduling`, wrapping `UNUserNotificationCenter`.
@MainActor
final class NotificationManager: NotificationScheduling {
    private let center = UNUserNotificationCenter.current()
    private let reminderIdentifier = "stride.dailyReminder"

    func authorizationStatus() async -> PermissionStatus {
        await PermissionStatus(center.notificationSettings().authorizationStatus)
    }

    func requestAuthorization() async -> Bool {
        await (try? center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func scheduleDailyReminder(hour: Int, minute: Int) async {
        cancelDailyReminder()
        let content = UNMutableNotificationContent()
        content.title = "Time for a run"
        content.body = "Lace up and log a run with Stride."
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: reminderIdentifier, content: content, trigger: trigger)
        try? await center.add(request)
    }

    func cancelDailyReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [reminderIdentifier])
    }

    func sendMilestone(title: String, body: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        // No trigger → delivered immediately.
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        try? await center.add(request)
    }
}

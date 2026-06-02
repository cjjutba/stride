import Foundation
@testable import Stride

/// Scriptable test double for `NotificationScheduling`.
@MainActor
final class FakeNotificationScheduler: NotificationScheduling {
    var authorization: PermissionStatus = .notDetermined
    var grantsOnRequest = true
    private(set) var requestAuthorizationCallCount = 0
    private(set) var dailyReminderScheduled = false
    private(set) var scheduledHour: Int?
    private(set) var scheduledMinute: Int?
    private(set) var milestones: [(title: String, body: String)] = []

    func authorizationStatus() async -> PermissionStatus {
        authorization
    }

    func requestAuthorization() async -> Bool {
        requestAuthorizationCallCount += 1
        if grantsOnRequest { authorization = .authorized }
        return authorization == .authorized
    }

    func scheduleDailyReminder(hour: Int, minute: Int) async {
        dailyReminderScheduled = true
        scheduledHour = hour
        scheduledMinute = minute
    }

    func cancelDailyReminder() {
        dailyReminderScheduled = false
        scheduledHour = nil
        scheduledMinute = nil
    }

    func sendMilestone(title: String, body: String) async {
        milestones.append((title, body))
    }
}

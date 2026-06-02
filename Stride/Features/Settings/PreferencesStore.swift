import Foundation
import SwiftData

/// Observable wrapper over the singleton `Preferences`, applying side effects
/// (scheduling reminders, requesting notification authorization) when changed.
@MainActor
@Observable
final class PreferencesStore {
    private let modelContext: ModelContext
    private let scheduler: NotificationScheduling
    private(set) var preferences: Preferences
    private(set) var notificationStatus: PermissionStatus = .notDetermined

    init(modelContext: ModelContext, scheduler: NotificationScheduling) {
        self.modelContext = modelContext
        self.scheduler = scheduler
        preferences = (try? PersistenceService(modelContext: modelContext).preferences()) ?? Preferences()
    }

    static var defaultReminderTime: Date {
        Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: .now) ?? .now
    }

    var distanceUnit: DistanceUnit {
        preferences.distanceUnit
    }

    var reminderEnabled: Bool {
        preferences.reminderEnabled
    }

    var reminderTime: Date {
        preferences.reminderTime ?? Self.defaultReminderTime
    }

    var milestoneAlertsEnabled: Bool {
        preferences.milestoneAlertsEnabled
    }

    func setDistanceUnit(_ unit: DistanceUnit) {
        preferences.distanceUnit = unit
        save()
    }

    func setReminderEnabled(_ enabled: Bool) async {
        if enabled, preferences.reminderTime == nil { preferences.reminderTime = Self.defaultReminderTime }
        preferences.reminderEnabled = enabled
        save()
        await applyReminder()
    }

    func setReminderTime(_ time: Date) async {
        preferences.reminderTime = time
        save()
        await applyReminder()
    }

    func setMilestoneAlertsEnabled(_ enabled: Bool) async {
        if enabled, await ensureAuthorized() == false {
            // Don't leave the toggle on if notifications were denied.
            preferences.milestoneAlertsEnabled = false
            save()
            await refreshNotificationStatus()
            return
        }
        preferences.milestoneAlertsEnabled = enabled
        save()
        await refreshNotificationStatus()
    }

    func refreshNotificationStatus() async {
        notificationStatus = await scheduler.authorizationStatus()
    }

    /// Sends an in-run milestone alert if the user enabled them.
    func notifyMilestone(for split: SplitData) async {
        guard preferences.milestoneAlertsEnabled else { return }
        let unit = preferences.distanceUnit
        await scheduler.sendMilestone(
            title: "\(split.index) \(unit.abbreviation) done",
            body: "Pace \(PaceFormatter.string(secondsPerKilometer: split.paceSecPerKm, unit: unit))"
        )
    }

    private func applyReminder() async {
        guard preferences.reminderEnabled, let time = preferences.reminderTime else {
            scheduler.cancelDailyReminder()
            await refreshNotificationStatus()
            return
        }
        guard await ensureAuthorized() else {
            preferences.reminderEnabled = false
            save()
            await refreshNotificationStatus()
            return
        }
        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
        await scheduler.scheduleDailyReminder(hour: components.hour ?? 8, minute: components.minute ?? 0)
        await refreshNotificationStatus()
    }

    private func ensureAuthorized() async -> Bool {
        switch await scheduler.authorizationStatus() {
        case .authorized: true
        case .notDetermined: await scheduler.requestAuthorization()
        default: false
        }
    }

    private func save() {
        try? modelContext.save()
    }
}

import SwiftUI

/// Settings: units, run reminders, in-run milestone alerts, privacy, and version.
struct SettingsView: View {
    @Environment(PreferencesStore.self) private var preferences

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        return "\(version ?? "0") (\(build ?? "0"))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Units") {
                    Picker("Distance", selection: unitBinding) {
                        ForEach(DistanceUnit.allCases) { unit in
                            Text(unit == .kilometers ? "Kilometers" : "Miles").tag(unit)
                        }
                    }
                }

                Section {
                    Toggle("Daily Run Reminder", isOn: reminderEnabledBinding)
                    if preferences.reminderEnabled {
                        DatePicker("Time", selection: reminderTimeBinding, displayedComponents: .hourAndMinute)
                    }
                    Toggle("Milestone Alerts", isOn: milestoneBinding)
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Milestone alerts notify you each \(preferences.distanceUnit.abbreviation) during a run.")
                }

                if preferences.notificationStatus == .denied {
                    Section {
                        Label("Notifications are turned off in Settings.", systemImage: "bell.slash")
                            .foregroundStyle(StrideColor.secondaryText)
                    }
                }

                Section("Privacy") {
                    Label("100% on-device — nothing leaves your phone", systemImage: "lock.shield")
                }
                Section("About") {
                    LabeledContent("Version", value: appVersion)
                }
            }
            .navigationTitle("Settings")
        }
        .task { await preferences.refreshNotificationStatus() }
    }

    private var unitBinding: Binding<DistanceUnit> {
        Binding(get: { preferences.distanceUnit }, set: { preferences.setDistanceUnit($0) })
    }

    private var reminderEnabledBinding: Binding<Bool> {
        Binding(
            get: { preferences.reminderEnabled },
            set: { value in Task { await preferences.setReminderEnabled(value) } }
        )
    }

    private var reminderTimeBinding: Binding<Date> {
        Binding(get: { preferences.reminderTime }, set: { value in Task { await preferences.setReminderTime(value) } })
    }

    private var milestoneBinding: Binding<Bool> {
        Binding(
            get: { preferences.milestoneAlertsEnabled },
            set: { value in Task { await preferences.setMilestoneAlertsEnabled(value) } }
        )
    }
}

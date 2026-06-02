import SwiftUI

/// Placeholder for Settings. Units and reminder controls are wired in later
/// phases; for now it surfaces the app's privacy posture and version.
struct SettingsView: View {
    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        return "\(version ?? "0") (\(build ?? "0"))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Privacy") {
                    Label("100% on-device — nothing leaves your phone", systemImage: "lock.shield")
                        .foregroundStyle(StrideColor.primaryText)
                }
                Section("About") {
                    LabeledContent("Version", value: appVersion)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}

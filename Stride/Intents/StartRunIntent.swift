import AppIntents

/// "Start a run" exposed to Siri and Shortcuts. Opens the app and signals it to
/// jump to the Run tab so the user can begin tracking.
struct StartRunIntent: AppIntent {
    static let title: LocalizedStringResource = "Start a Run"
    static let description = IntentDescription("Starts tracking a new run in Stride.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        StartRunSignal.requestStart()
        return .result()
    }
}

/// Registers the run shortcut so it appears in Shortcuts and works with Siri.
struct StrideAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartRunIntent(),
            phrases: [
                "Start a run with \(.applicationName)",
                "Start a \(.applicationName) run"
            ],
            shortTitle: "Start a Run",
            systemImageName: "figure.run"
        )
    }
}

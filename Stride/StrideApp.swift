import SwiftData
import SwiftUI

/// The Stride application entry point.
///
/// Stride is a private, on-device running & workout tracker. All persistence is
/// local (SwiftData) — see `design/data-model.md`.
@main
struct StrideApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var navigation = AppNavigation()
    @State private var runSession = RunSessionFactory.make()
    @State private var recorder = RunRecorder(modelContext: StrideModelContainer.shared.mainContext)
    @State private var healthSync = HealthSyncFactory.make()
    @State private var liveActivity = LiveActivityController()
    @State private var preferences = PreferencesStore(
        modelContext: StrideModelContainer.shared.mainContext,
        scheduler: NotificationManager()
    )

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(navigation)
                .environment(runSession)
                .environment(recorder)
                .environment(healthSync)
                .environment(liveActivity)
                .environment(preferences)
                .task {
                    // Checkpoint + push the Live Activity from location ingestion
                    // so both keep working while backgrounded / screen-locked.
                    runSession.onCheckpoint = { session in
                        recorder.checkpoint(session)
                        Task { await liveActivity.update(from: session) }
                    }
                    runSession.onSplit = { split in
                        Task { await preferences.notifyMilestone(for: split) }
                    }
                    runSession.distanceUnit = preferences.distanceUnit
                    configureForLaunchArguments()
                    WidgetUpdater.refresh(modelContext: StrideModelContainer.shared.mainContext)
                    if StartRunSignal.consumeStart() { navigation.showRun() }
                }
                .onOpenURL { url in
                    // Widget / Shortcuts deep link: stride://start → the Run tab.
                    if url.scheme == "stride", url.host == "start" {
                        navigation.showRun()
                    }
                }
                .onChange(of: scenePhase) { _, phase in
                    // Siri / Shortcuts "Start a run" opens the app; act on it here.
                    if phase == .active, StartRunSignal.consumeStart() {
                        navigation.showRun()
                    }
                }
        }
        .modelContainer(StrideModelContainer.shared)
    }

    /// Applies test/screenshot launch arguments (no-ops in normal use):
    /// `-StrideResetStore` wipes runs, `-StrideSeedDemo` seeds demo runs,
    /// `-StrideStartTab <run|history|settings>` picks the initial tab.
    @MainActor
    private func configureForLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        let context = StrideModelContainer.shared.mainContext

        if arguments.contains("-StrideResetStore") {
            try? context.delete(model: Run.self)
            try? context.save()
        }
        if arguments.contains("-StrideSeedDemo") {
            let isEmpty = (try? context.fetchCount(FetchDescriptor<Run>())) == 0
            if isEmpty { DemoData.seed(into: context, runCount: 6) }
        }
        switch UserDefaults.standard.string(forKey: "StrideStartTab") {
        case "history": navigation.selectedTab = .history
        case "settings": navigation.selectedTab = .settings
        case "run": navigation.selectedTab = .run
        default: break
        }
    }
}

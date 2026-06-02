import SwiftData
import SwiftUI

/// The Stride application entry point.
///
/// Stride is a private, on-device running & workout tracker. All persistence is
/// local (SwiftData) — see `design/data-model.md`.
@main
struct StrideApp: App {
    @State private var navigation = AppNavigation()
    @State private var runSession = RunSessionFactory.make()
    @State private var recorder = RunRecorder(modelContext: StrideModelContainer.shared.mainContext)
    @State private var healthSync = HealthSyncFactory.make()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(navigation)
                .environment(runSession)
                .environment(recorder)
                .environment(healthSync)
                .task {
                    // Checkpoint from location ingestion so it keeps persisting
                    // the in-progress run while backgrounded / screen-locked.
                    runSession.onCheckpoint = { recorder.checkpoint($0) }
                    configureForLaunchArguments()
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

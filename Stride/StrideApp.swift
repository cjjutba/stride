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

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(navigation)
                .environment(runSession)
                .environment(recorder)
                .task {
                    // Checkpoint from location ingestion so it keeps persisting
                    // the in-progress run while backgrounded / screen-locked.
                    runSession.onCheckpoint = { recorder.checkpoint($0) }
                }
        }
        .modelContainer(StrideModelContainer.shared)
    }
}

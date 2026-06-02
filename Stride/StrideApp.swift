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

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(navigation)
                .environment(runSession)
        }
        .modelContainer(StrideModelContainer.shared)
    }
}

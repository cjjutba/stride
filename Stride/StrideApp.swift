import SwiftUI

/// The Stride application entry point.
///
/// Stride is a private, on-device running & workout tracker. All persistence is
/// local (SwiftData) — see `design/data-model.md`. The on-device SwiftData
/// `ModelContainer` is wired in Task 1.3 once the `@Model` types
/// (`Run`, `RoutePoint`, `Split`, `Preferences`) exist.
@main
struct StrideApp: App {
    @State private var navigation = AppNavigation()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(navigation)
        }
        // Persistence: the on-device SwiftData ModelContainer is wired here in
        // Task 1.3, e.g. `.modelContainer(StrideModelContainer.shared)`.
    }
}

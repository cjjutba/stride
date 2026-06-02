import SwiftUI

/// The Stride application entry point.
///
/// Stride is a private, on-device running & workout tracker. All persistence is
/// local (SwiftData) — see `design/data-model.md`. The on-device SwiftData
/// `ModelContainer` is wired in Task 1.3 once the `@Model` types
/// (`Run`, `RoutePoint`, `Split`, `Preferences`) exist; the app shell below is
/// the buildable skeleton from Task 1.1.
@main
struct StrideApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Persistence: the on-device SwiftData ModelContainer is wired here in
        // Task 1.3, e.g. `.modelContainer(StrideModelContainer.shared)`.
    }
}

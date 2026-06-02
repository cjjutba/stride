import SwiftUI

/// The three top-level destinations.
enum AppTab: Hashable {
    case run
    case history
    case settings
}

/// App-wide navigation state. Kept observable and injected through the
/// environment so future entry points (the Phase 4 widget / App Intent
/// "Start a run" deep link) can drive the selected tab.
@MainActor
@Observable
final class AppNavigation {
    var selectedTab: AppTab = .run

    /// Switches to the Run tab. Deep-link entry point for "Start a run".
    func showRun() {
        selectedTab = .run
    }
}

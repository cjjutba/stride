import SwiftUI
import WidgetKit

/// The widget extension entry point. Hosts the run Live Activity (Task 4.1) and
/// the home-screen stats widget (added in Task 4.2).
@main
struct StrideWidgetBundle: WidgetBundle {
    var body: some Widget {
        RunLiveActivity()
        StrideStatsWidget()
    }
}

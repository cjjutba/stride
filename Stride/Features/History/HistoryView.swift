import SwiftUI

/// Placeholder for the run history list (built in Phase 3). Shows the empty
/// state that the real `@Query`-backed list will fall back to.
struct HistoryView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("No Runs Yet", systemImage: "figure.run")
            } description: {
                Text("Your completed runs will appear here once you finish your first run.")
            }
            .navigationTitle("History")
        }
    }
}

#Preview {
    HistoryView()
}

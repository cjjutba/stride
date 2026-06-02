import SwiftUI

/// The root tab shell: Run · History · Settings. Each tab owns its own
/// `NavigationStack` so navigation state is isolated per tab.
struct RootTabView: View {
    @Environment(AppNavigation.self) private var navigation

    var body: some View {
        @Bindable var navigation = navigation
        TabView(selection: $navigation.selectedTab) {
            Tab("Run", systemImage: "figure.run", value: AppTab.run) {
                RunView()
            }
            Tab("History", systemImage: "list.bullet.rectangle", value: AppTab.history) {
                HistoryView()
            }
            Tab("Settings", systemImage: "gearshape", value: AppTab.settings) {
                SettingsView()
            }
        }
    }
}

#Preview {
    RootTabView()
        .environment(AppNavigation())
}

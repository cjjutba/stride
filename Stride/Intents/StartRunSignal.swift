import Foundation

/// A one-shot "start a run" request from the App Intent / Shortcut, passed via
/// the shared App Group so the app can act on it when it becomes active.
enum StartRunSignal {
    private static let key = "stridePendingStartRun"

    static func requestStart() {
        UserDefaults(suiteName: WidgetStatsStore.appGroup)?.set(true, forKey: key)
    }

    /// Returns true once if a start was requested, clearing the flag.
    static func consumeStart() -> Bool {
        guard let defaults = UserDefaults(suiteName: WidgetStatsStore.appGroup),
              defaults.bool(forKey: key)
        else { return false }
        defaults.set(false, forKey: key)
        return true
    }
}

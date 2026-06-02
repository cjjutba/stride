import Foundation

/// Builds the app's `RunSessionStore`, choosing the location source. By default
/// it uses the real `LocationManager`; when launched with `-StrideReplayRun`
/// (simulator / UI tests, where real GPS isn't available) it replays a synthetic
/// route instead.
enum RunSessionFactory {
    /// Launch argument that switches the app to the replay location provider.
    static let replayArgument = "-StrideReplayRun"

    @MainActor
    static func make(distanceUnit: DistanceUnit = .localeDefault) -> RunSessionStore {
        RunSessionStore(locationProvider: makeProvider(), distanceUnit: distanceUnit)
    }

    @MainActor
    private static func makeProvider() -> LocationProviding {
        if ProcessInfo.processInfo.arguments.contains(replayArgument) {
            return ReplayLocationProvider(route: SyntheticRoute.demoRun())
        }
        return LocationManager()
    }
}

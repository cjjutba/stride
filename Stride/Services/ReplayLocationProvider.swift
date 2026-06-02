import CoreLocation

/// A `LocationProviding` that replays a fixed sequence of locations, for driving
/// simulated runs in the simulator and UI tests (the simulator can't deliver real
/// GPS). Selected via a launch argument; never used on device.
@MainActor
final class ReplayLocationProvider: LocationProviding {
    private(set) var authorizationStatus: CLAuthorizationStatus
    private let route: [CLLocation]
    private let interval: Duration

    private var locationContinuation: AsyncStream<CLLocation>.Continuation?
    private var authorizationContinuation: AsyncStream<CLAuthorizationStatus>.Continuation?
    private var replayTask: Task<Void, Never>?

    init(
        route: [CLLocation],
        interval: Duration = .milliseconds(250),
        authorizationStatus: CLAuthorizationStatus = .authorizedWhenInUse
    ) {
        self.route = route
        self.interval = interval
        self.authorizationStatus = authorizationStatus
    }

    func requestWhenInUseAuthorization() {
        setAuthorization(.authorizedWhenInUse)
    }

    func requestAlwaysAuthorization() {
        setAuthorization(.authorizedAlways)
    }

    func authorizationUpdates() -> AsyncStream<CLAuthorizationStatus> {
        AsyncStream { continuation in
            authorizationContinuation = continuation
            continuation.yield(authorizationStatus)
        }
    }

    func locationUpdates() -> AsyncStream<CLLocation> {
        AsyncStream { continuation in
            locationContinuation = continuation
        }
    }

    func startUpdates() {
        replayTask?.cancel()
        replayTask = Task { [weak self, route, interval] in
            for location in route {
                if Task.isCancelled { return }
                self?.locationContinuation?.yield(location)
                try? await Task.sleep(for: interval)
            }
        }
    }

    func stopUpdates() {
        replayTask?.cancel()
        replayTask = nil
    }

    private func setAuthorization(_ status: CLAuthorizationStatus) {
        authorizationStatus = status
        authorizationContinuation?.yield(status)
    }
}

import CoreLocation
@testable import Stride

/// Scriptable test double for `LocationProviding`. Lets tests drive
/// authorization changes and feed a sequence of location fixes into the engine.
///
/// Single-consumer: call `locationUpdates()` / `authorizationUpdates()` once and
/// keep the stream; the location stream buffers fixes, so `emit(_:)` may be
/// called before or after subscribing. `stopUpdates()` pauses delivery without
/// ending the stream (so start → stop → start works); `finishLocations()` ends it.
@MainActor
final class FakeLocationProvider: LocationProviding {
    private(set) var authorizationStatus: CLAuthorizationStatus
    private(set) var requestWhenInUseCallCount = 0
    private(set) var requestAlwaysCallCount = 0
    private(set) var isUpdating = false

    private var locationContinuation: AsyncStream<CLLocation>.Continuation?
    private var authorizationContinuation: AsyncStream<CLAuthorizationStatus>.Continuation?

    init(authorizationStatus: CLAuthorizationStatus = .notDetermined) {
        self.authorizationStatus = authorizationStatus
    }

    func requestWhenInUseAuthorization() {
        requestWhenInUseCallCount += 1
    }

    func requestAlwaysAuthorization() {
        requestAlwaysCallCount += 1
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
        isUpdating = true
    }

    func stopUpdates() {
        isUpdating = false
    }

    // MARK: - Test hooks

    /// Updates the reported authorization and notifies observers.
    func setAuthorization(_ status: CLAuthorizationStatus) {
        authorizationStatus = status
        authorizationContinuation?.yield(status)
    }

    /// Feeds a location fix into `locationUpdates()`.
    func emit(_ location: CLLocation) {
        locationContinuation?.yield(location)
    }

    /// Ends the location stream.
    func finishLocations() {
        locationContinuation?.finish()
    }
}

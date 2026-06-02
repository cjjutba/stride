import CoreLocation

/// Abstraction over the device's location source so the run engine can be
/// driven by either the real `CLLocationManager` (Phase 2.2) or a fake in tests.
/// The implementation owns the authorization state machine and emits filtered
/// location fixes.
///
/// `@MainActor`-isolated: the real `CLLocationManager` and its delegate run on
/// the main actor, and the engine that consumes this is also `@MainActor`.
@MainActor
protocol LocationProviding: AnyObject {
    /// The current CoreLocation authorization status. Exposed as the raw
    /// `CLAuthorizationStatus` (not the flattened `PermissionStatus`) so callers
    /// can distinguish "when in use" from "always" and decide whether to escalate
    /// to the background prompt.
    var authorizationStatus: CLAuthorizationStatus { get }

    /// Requests "when in use" authorization (the first prompt).
    func requestWhenInUseAuthorization()

    /// Requests "always" authorization, required for background tracking.
    func requestAlwaysAuthorization()

    /// A stream of authorization-status changes.
    func authorizationUpdates() -> AsyncStream<CLAuthorizationStatus>

    /// A stream of location fixes delivered between `startUpdates()` and
    /// `stopUpdates()`.
    func locationUpdates() -> AsyncStream<CLLocation>

    /// Begins delivering location fixes.
    func startUpdates()

    /// Stops delivering location fixes.
    func stopUpdates()
}

extension PermissionStatus {
    /// Maps a CoreLocation authorization status to the app's unified status.
    init(_ status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined: self = .notDetermined
        case .restricted: self = .restricted
        case .denied: self = .denied
        case .authorizedAlways, .authorizedWhenInUse: self = .authorized
        @unknown default: self = .denied
        }
    }
}

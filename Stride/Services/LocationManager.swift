import CoreLocation
import OSLog

/// The real `LocationProviding`, wrapping `CLLocationManager`. Owns the
/// authorization state machine, enables background updates (for screen-locked
/// tracking), filters by accuracy/distance at the CoreLocation layer, and bridges
/// delegate callbacks into `AsyncStream`s.
///
/// Main-actor isolated: `CLLocationManager` and its delegate are driven on the
/// main run loop. Not unit-tested (it's a thin system adapter); verified on a
/// real device by CJ and, in the simulator, via `ReplayLocationProvider`.
@MainActor
final class LocationManager: NSObject, LocationProviding {
    private let manager = CLLocationManager()
    private let logger = Logger(subsystem: "com.cjjutba.stride", category: "location")

    private var locationContinuation: AsyncStream<CLLocation>.Continuation?
    private var authorizationContinuation: AsyncStream<CLAuthorizationStatus>.Continuation?

    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
        manager.activityType = .fitness
        // Keep tracking continuous; the run's own pause is user-driven.
        manager.pausesLocationUpdatesAutomatically = false
        // Requires the `location` background mode (set in Info.plist) + "always".
        manager.allowsBackgroundLocationUpdates = true
        manager.showsBackgroundLocationIndicator = true
    }

    func requestWhenInUseAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    func requestAlwaysAuthorization() {
        manager.requestAlwaysAuthorization()
    }

    func authorizationUpdates() -> AsyncStream<CLAuthorizationStatus> {
        AsyncStream { continuation in
            authorizationContinuation = continuation
            continuation.yield(manager.authorizationStatus)
        }
    }

    func locationUpdates() -> AsyncStream<CLLocation> {
        AsyncStream { continuation in
            locationContinuation = continuation
        }
    }

    func startUpdates() {
        manager.startUpdatingLocation()
    }

    func stopUpdates() {
        manager.stopUpdatingLocation()
    }
}

extension LocationManager: CLLocationManagerDelegate {
    // CLLocationManager delivers callbacks on the run loop it was created on —
    // here the main actor — so `assumeIsolated` is safe.

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        MainActor.assumeIsolated {
            for location in locations {
                locationContinuation?.yield(location)
            }
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        MainActor.assumeIsolated {
            // Read the status via `self` (main-actor isolated) rather than the
            // non-Sendable `manager` parameter.
            _ = authorizationContinuation?.yield(authorizationStatus)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        MainActor.assumeIsolated {
            logger.error("Location update failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}

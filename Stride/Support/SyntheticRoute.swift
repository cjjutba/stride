import CoreLocation
import Foundation

/// Generates a believable running route as `CLLocation`s, used by
/// `ReplayLocationProvider` to drive simulated runs in the simulator / UI tests.
enum SyntheticRoute {
    /// A ~`pointCount`-fix run starting `start`, one fix per second at ~3 m/s,
    /// curving gently. Timestamps are realistic so the engine's speed/pace math
    /// behaves as it would on a real run.
    static func demoRun(pointCount: Int = 90, start: Date = Date()) -> [CLLocation] {
        let origin = CLLocationCoordinate2D(latitude: 14.5995, longitude: 120.9842)
        // ~0.000025° latitude ≈ 2.8 m; combined with longitude ≈ 3 m/fix ≈ 3 m/s.
        return (0 ..< pointCount).map { step in
            let progress = Double(step)
            let curve = sin(progress / 12) * 0.0004
            return CLLocation(
                coordinate: CLLocationCoordinate2D(
                    latitude: origin.latitude + progress * 0.000025,
                    longitude: origin.longitude + progress * 0.000018 + curve
                ),
                altitude: 10 + sin(progress / 20) * 4,
                horizontalAccuracy: 5,
                verticalAccuracy: 5,
                course: 0,
                speed: 3,
                timestamp: start.addingTimeInterval(progress)
            )
        }
    }
}

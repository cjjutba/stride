import CoreLocation

/// Reduces a long route to a bounded number of evenly-spaced points for smooth
/// map rendering. A run can hold thousands of fixes; drawing them all makes the
/// `MapPolyline` janky, while ~300 points is visually indistinguishable.
enum RouteDecimator {
    /// Returns at most `maxCount` evenly-spaced coordinates, always preserving the
    /// first and last point. Returns the input unchanged when it's already small.
    static func decimate(_ coordinates: [CLLocationCoordinate2D], maxCount: Int = 300) -> [CLLocationCoordinate2D] {
        guard coordinates.count > maxCount, maxCount >= 2 else { return coordinates }
        let step = Double(coordinates.count - 1) / Double(maxCount - 1)
        return (0 ..< maxCount).map { index in
            coordinates[Int((Double(index) * step).rounded())]
        }
    }
}

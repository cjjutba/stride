import CoreLocation
import Foundation

/// Geospatial helpers kept free of CoreLocation's manager so they're unit-testable.
enum GeoMath {
    /// Mean Earth radius in meters.
    static let earthRadiusMeters = 6_371_000.0

    /// Great-circle distance between two coordinates using the Haversine formula.
    /// Accurate to well within GPS noise for the short fix-to-fix segments of a run.
    static func haversineMeters(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) -> Double {
        let lat1 = start.latitude * .pi / 180
        let lat2 = end.latitude * .pi / 180
        let deltaLat = (end.latitude - start.latitude) * .pi / 180
        let deltaLon = (end.longitude - start.longitude) * .pi / 180

        let haversine = sin(deltaLat / 2) * sin(deltaLat / 2)
            + cos(lat1) * cos(lat2) * sin(deltaLon / 2) * sin(deltaLon / 2)
        let centralAngle = 2 * atan2(sqrt(haversine), sqrt(1 - haversine))
        return earthRadiusMeters * centralAngle
    }
}

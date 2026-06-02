import CoreLocation
import Foundation
import SwiftData

/// One GPS fix along a run's route. A run can hold hundreds of these, so they're
/// a related `@Model` (cascade-deleted with the run) and read lazily/sorted by
/// `timestamp` for the detail map.
@Model
final class RoutePoint {
    var id: UUID
    /// Inverse of `Run.route`.
    var run: Run?
    var latitude: Double
    var longitude: Double
    var altitudeMeters: Double?
    var timestamp: Date
    var speedMetersPerSec: Double?
    /// Horizontal accuracy in meters; used to filter noisy fixes.
    var horizontalAccuracy: Double?

    init(
        id: UUID = UUID(),
        latitude: Double,
        longitude: Double,
        altitudeMeters: Double? = nil,
        timestamp: Date,
        speedMetersPerSec: Double? = nil,
        horizontalAccuracy: Double? = nil,
        run: Run? = nil
    ) {
        self.id = id
        self.latitude = latitude
        self.longitude = longitude
        self.altitudeMeters = altitudeMeters
        self.timestamp = timestamp
        self.speedMetersPerSec = speedMetersPerSec
        self.horizontalAccuracy = horizontalAccuracy
        self.run = run
    }

    /// Convenience accessor for MapKit / CoreLocation interop.
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

import Foundation

/// The unit a user prefers for distance and pace. Distances are always *stored*
/// in SI meters; this only affects presentation (see `design/data-model.md`).
enum DistanceUnit: String, Codable, CaseIterable, Identifiable {
    case kilometers
    case miles

    var id: String {
        rawValue
    }

    /// The Foundation length unit this maps to.
    var unitLength: UnitLength {
        switch self {
        case .kilometers: .kilometers
        case .miles: .miles
        }
    }

    /// One "lap" in meters for split computation (1 km vs 1 mile).
    var splitDistanceMeters: Double {
        switch self {
        case .kilometers: 1000
        case .miles: 1609.344
        }
    }

    /// Short suffix shown after a distance, e.g. "km" / "mi".
    var abbreviation: String {
        switch self {
        case .kilometers: "km"
        case .miles: "mi"
        }
    }

    /// The sensible default for the user's current locale.
    static var localeDefault: DistanceUnit {
        Locale.current.measurementSystem == .metric ? .kilometers : .miles
    }
}

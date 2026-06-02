import Foundation

/// Formats a duration in seconds as `M:SS` (or `H:MM:SS` past an hour).
enum DurationFormatter {
    static func string(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let secs = total % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, secs)
            : String(format: "%d:%02d", minutes, secs)
    }
}

/// Formats a distance (stored in meters) in the user's unit, e.g. "3.21 km".
enum DistanceFormatter {
    /// The numeric distance in the given unit (for charts / labels).
    static func value(meters: Double, unit: DistanceUnit) -> Double {
        Measurement(value: meters, unit: UnitLength.meters).converted(to: unit.unitLength).value
    }

    static func string(meters: Double, unit: DistanceUnit, fractionDigits: Int = 2) -> String {
        String(format: "%.\(fractionDigits)f %@", value(meters: meters, unit: unit), unit.abbreviation)
    }
}

/// Formats a pace (seconds per kilometer) in the user's unit, e.g. "5:24 /km".
/// Returns a placeholder when pace is unavailable (no movement yet).
enum PaceFormatter {
    static let placeholder = "--:--"

    static func string(secondsPerKilometer: Double?, unit: DistanceUnit) -> String {
        guard let secondsPerKilometer, secondsPerKilometer.isFinite, secondsPerKilometer > 0 else {
            return placeholder
        }
        let secondsPerUnit = unit == .kilometers ? secondsPerKilometer : secondsPerKilometer * 1.609344
        let total = Int(secondsPerUnit.rounded())
        return String(format: "%d:%02d /%@", total / 60, total % 60, unit.abbreviation)
    }
}

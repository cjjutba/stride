import Foundation

/// A computed lap (km or mile) during a live run. A value type produced by the
/// engine; persisted as a `Split` `@Model` when the run is saved (Phase 3).
struct SplitData: Equatable {
    /// 1-based lap number.
    let index: Int
    /// Distance of this lap in meters (≈ 1000 m or 1609.344 m).
    let distanceMeters: Double
    /// Time spent on this lap, in seconds.
    let durationSeconds: TimeInterval
    /// Lap pace, seconds per kilometer.
    let paceSecPerKm: Double
}

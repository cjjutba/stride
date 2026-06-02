import Foundation
import SwiftData

/// A per-lap breakdown of a run (one kilometre or one mile, per the user's unit
/// preference at the time of recording).
@Model
final class Split {
    var id: UUID
    /// Inverse of `Run.splits`.
    var run: Run?
    /// 1-based lap number.
    var index: Int
    /// Distance covered in this split (usually 1000 m or 1609.344 m).
    var distanceMeters: Double
    /// Time spent on this split, in seconds.
    var durationSeconds: Double
    /// Pace for this split, seconds per kilometre (derived).
    var paceSecPerKm: Double

    init(
        id: UUID = UUID(),
        index: Int,
        distanceMeters: Double,
        durationSeconds: Double,
        paceSecPerKm: Double,
        run: Run? = nil
    ) {
        self.id = id
        self.index = index
        self.distanceMeters = distanceMeters
        self.durationSeconds = durationSeconds
        self.paceSecPerKm = paceSecPerKm
        self.run = run
    }
}

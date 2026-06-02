import Foundation
import SwiftData

/// A single run. Distances are stored in SI meters, durations in seconds; the
/// UI converts to km/mi at the presentation edge. Summary fields
/// (`distanceMeters`, `durationSeconds`, `averagePaceSecPerKm`) are persisted so
/// the history list reads fast without walking the route.
@Model
final class Run {
    @Attribute(.unique) var id: UUID
    var startedAt: Date
    /// `nil` while the run is in progress.
    var endedAt: Date?
    /// Accumulated distance in meters.
    var distanceMeters: Double
    /// Moving time in seconds (excludes paused intervals).
    var durationSeconds: Double
    /// Average pace, seconds per kilometer (derived, stored for fast reads).
    var averagePaceSecPerKm: Double
    var elevationGainMeters: Double?
    /// Active energy in kilocalories, from Health when available.
    var activeCalories: Double?
    var source: RunSource
    var notes: String?
    /// Links to the saved `HKWorkout`, once written to Apple Health.
    var healthKitWorkoutUUID: UUID?
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \RoutePoint.run)
    var route: [RoutePoint]

    @Relationship(deleteRule: .cascade, inverse: \Split.run)
    var splits: [Split]

    init(
        id: UUID = UUID(),
        startedAt: Date,
        endedAt: Date? = nil,
        distanceMeters: Double = 0,
        durationSeconds: Double = 0,
        averagePaceSecPerKm: Double = 0,
        elevationGainMeters: Double? = nil,
        activeCalories: Double? = nil,
        source: RunSource = .tracked,
        notes: String? = nil,
        healthKitWorkoutUUID: UUID? = nil,
        createdAt: Date = .now,
        route: [RoutePoint] = [],
        splits: [Split] = []
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.distanceMeters = distanceMeters
        self.durationSeconds = durationSeconds
        self.averagePaceSecPerKm = averagePaceSecPerKm
        self.elevationGainMeters = elevationGainMeters
        self.activeCalories = activeCalories
        self.source = source
        self.notes = notes
        self.healthKitWorkoutUUID = healthKitWorkoutUUID
        self.createdAt = createdAt
        self.route = route
        self.splits = splits
    }

    /// True once the run has finished.
    var isCompleted: Bool {
        endedAt != nil
    }

    /// Route fixes in chronological order (the SwiftData relationship is a set).
    var orderedRoute: [RoutePoint] {
        route.sorted { $0.timestamp < $1.timestamp }
    }

    /// Splits in ascending lap order.
    var orderedSplits: [Split] {
        splits.sorted { $0.index < $1.index }
    }
}

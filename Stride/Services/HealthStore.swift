import CoreLocation
import Foundation
import HealthKit

/// A completed run, in the shape Apple Health needs. Decouples the save call
/// from the SwiftData `Run` model. (`HKWorkout` + `HKWorkoutRoute` writing is
/// implemented by the real `HealthKitManager` in Phase 3.2.)
struct WorkoutSummary {
    let startedAt: Date
    let endedAt: Date
    let distanceMeters: Double
    let activeEnergyKilocalories: Double?
    /// Full route fixes (with timestamps) for the `HKWorkoutRoute`.
    let route: [CLLocation]
}

/// Abstraction over Apple Health so the save flow is unit-testable with a fake.
/// The real implementation wraps `HKHealthStore` and runs on the main actor.
@MainActor
protocol HealthStore: AnyObject {
    /// Whether Health data is available on this device (false on iPad, etc.).
    var isHealthDataAvailable: Bool { get }

    /// The current sharing (write) authorization for workouts.
    func workoutAuthorizationStatus() -> PermissionStatus

    /// Requests authorization to write workouts and routes.
    func requestAuthorization() async throws

    /// Saves the run to Apple Health and returns the created workout's UUID.
    func save(_ workout: WorkoutSummary) async throws -> UUID
}

extension PermissionStatus {
    /// Maps a HealthKit sharing authorization status to the app's unified status.
    init(healthKit status: HKAuthorizationStatus) {
        switch status {
        case .notDetermined: self = .notDetermined
        case .sharingDenied: self = .denied
        case .sharingAuthorized: self = .authorized
        @unknown default: self = .denied
        }
    }
}

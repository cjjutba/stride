import Foundation
@testable import Stride

/// Scriptable test double for `HealthStore`. Records saved workouts and lets
/// tests simulate authorization outcomes and save failures.
@MainActor
final class FakeHealthStore: HealthStore {
    var isHealthDataAvailable = true
    var authorization: PermissionStatus = .notDetermined
    /// Whether `requestAuthorization()` grants access (set false to simulate a denial).
    var grantsOnRequest = true
    var saveError: Error?
    var nextWorkoutUUID = UUID()
    private(set) var requestAuthorizationCallCount = 0
    private(set) var savedWorkouts: [WorkoutSummary] = []

    func workoutAuthorizationStatus() -> PermissionStatus {
        authorization
    }

    func requestAuthorization() async throws {
        requestAuthorizationCallCount += 1
        authorization = grantsOnRequest ? .authorized : .denied
    }

    func save(_ workout: WorkoutSummary) async throws -> UUID {
        if let saveError { throw saveError }
        savedWorkouts.append(workout)
        return nextWorkoutUUID
    }
}

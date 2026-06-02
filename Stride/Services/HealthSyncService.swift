import Foundation
import OSLog
import SwiftData

/// Coordinates writing completed runs to Apple Health. Wraps a `HealthStore`
/// (the real `HealthKitManager` or a fake) so the flow is unit-testable. Health
/// is optional: failures are logged, never surfaced as blocking errors.
@MainActor
@Observable
final class HealthSyncService {
    private let healthStore: HealthStore
    private let modelContext: ModelContext
    private let logger = Logger(subsystem: "com.cjjutba.stride", category: "health-sync")

    init(healthStore: HealthStore, modelContext: ModelContext) {
        self.healthStore = healthStore
        self.modelContext = modelContext
    }

    var isAvailable: Bool {
        healthStore.isHealthDataAvailable
    }

    var authorizationStatus: PermissionStatus {
        healthStore.workoutAuthorizationStatus()
    }

    func requestAuthorization() async {
        do {
            try await healthStore.requestAuthorization()
        } catch {
            logger.error("Health authorization failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Writes a completed run to Apple Health (requesting authorization if not yet
    /// determined) and stores the workout UUID on the run. A no-op when Health is
    /// unavailable, unauthorized, or the run is already synced.
    func sync(_ run: Run) async {
        guard healthStore.isHealthDataAvailable,
              let endedAt = run.endedAt,
              run.healthKitWorkoutUUID == nil
        else { return }

        if healthStore.workoutAuthorizationStatus() == .notDetermined {
            await requestAuthorization()
        }
        guard healthStore.workoutAuthorizationStatus() == .authorized else { return }

        do {
            let summary = WorkoutSummary(
                startedAt: run.startedAt,
                endedAt: endedAt,
                distanceMeters: run.distanceMeters,
                activeEnergyKilocalories: run.activeCalories,
                route: run.orderedRoute.map(\.asCLLocation)
            )
            run.healthKitWorkoutUUID = try await healthStore.save(summary)
            if modelContext.hasChanges { try modelContext.save() }
        } catch {
            logger.error("Health sync failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}

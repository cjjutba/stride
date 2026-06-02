import Foundation

/// A no-op `HealthStore` used for simulator / UI-test / screenshot runs, so
/// finishing a run doesn't trigger a real Apple Health authorization prompt.
@MainActor
final class DisabledHealthStore: HealthStore {
    var isHealthDataAvailable: Bool {
        false
    }

    func workoutAuthorizationStatus() -> PermissionStatus {
        .denied
    }

    func requestAuthorization() async throws {}
    func save(_ workout: WorkoutSummary) async throws -> UUID {
        UUID()
    }
}

/// Builds the app's `HealthSyncService`, using the real `HealthKitManager` except
/// in launch-argument-driven test/demo modes (where Health is disabled).
enum HealthSyncFactory {
    @MainActor
    static func make() -> HealthSyncService {
        let store: HealthStore = isTestMode ? DisabledHealthStore() : HealthKitManager()
        return HealthSyncService(healthStore: store, modelContext: StrideModelContainer.shared.mainContext)
    }

    private static var isTestMode: Bool {
        let arguments = ProcessInfo.processInfo.arguments
        return arguments.contains(RunSessionFactory.replayArgument) || arguments.contains("-StrideSeedDemo")
    }
}

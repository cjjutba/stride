import CoreLocation
import HealthKit
import OSLog

/// The real `HealthStore`, wrapping `HKHealthStore`. Writes a running `HKWorkout`
/// with distance, active energy, and an `HKWorkoutRoute` from the run's GPS fixes.
///
/// Not unit-tested (it's a system adapter — the save flow is tested via
/// `FakeHealthStore`); verified on a real device by CJ. Requires the HealthKit
/// entitlement + Info.plist usage strings.
@MainActor
final class HealthKitManager: HealthStore {
    enum HealthError: Error {
        case unavailable
        case saveFailed
    }

    private let healthStore = HKHealthStore()
    private let logger = Logger(subsystem: "com.cjjutba.stride", category: "health")

    var isHealthDataAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    private var shareTypes: Set<HKSampleType> {
        var types: Set<HKSampleType> = [HKObjectType.workoutType(), HKSeriesType.workoutRoute()]
        if let distance = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) {
            types.insert(distance)
        }
        if let energy = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
            types.insert(energy)
        }
        return types
    }

    func workoutAuthorizationStatus() -> PermissionStatus {
        PermissionStatus(healthKit: healthStore.authorizationStatus(for: HKObjectType.workoutType()))
    }

    func requestAuthorization() async throws {
        guard isHealthDataAvailable else { return }
        try await healthStore.requestAuthorization(toShare: shareTypes, read: [])
    }

    func save(_ workout: WorkoutSummary) async throws -> UUID {
        guard isHealthDataAvailable else { throw HealthError.unavailable }

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .running
        configuration.locationType = .outdoor

        let builder = HKWorkoutBuilder(healthStore: healthStore, configuration: configuration, device: .local())
        try await builder.beginCollection(at: workout.startedAt)
        try await builder.addSamples(quantitySamples(for: workout))
        try await builder.endCollection(at: workout.endedAt)

        guard let hkWorkout = try await builder.finishWorkout() else {
            throw HealthError.saveFailed
        }

        if !workout.route.isEmpty {
            let routeBuilder = HKWorkoutRouteBuilder(healthStore: healthStore, device: .local())
            try await routeBuilder.insertRouteData(workout.route)
            try await routeBuilder.finishRoute(with: hkWorkout, metadata: nil)
        }

        return hkWorkout.uuid
    }

    private func quantitySamples(for workout: WorkoutSummary) -> [HKSample] {
        var samples: [HKSample] = []
        let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning)
        if workout.distanceMeters > 0, let distanceType {
            samples.append(HKCumulativeQuantitySample(
                type: distanceType,
                quantity: HKQuantity(unit: .meter(), doubleValue: workout.distanceMeters),
                start: workout.startedAt,
                end: workout.endedAt
            ))
        }
        let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)
        if let kilocalories = workout.activeEnergyKilocalories, kilocalories > 0, let energyType {
            samples.append(HKCumulativeQuantitySample(
                type: energyType,
                quantity: HKQuantity(unit: .kilocalorie(), doubleValue: kilocalories),
                start: workout.startedAt,
                end: workout.endedAt
            ))
        }
        return samples
    }
}

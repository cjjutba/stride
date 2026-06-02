import CoreLocation
import HealthKit
@testable import Stride
import XCTest

/// Verifies the location/health abstractions are swappable with fakes and that
/// framework authorization statuses map onto the app's unified `PermissionStatus`.
@MainActor
final class PermissionAbstractionsTests: XCTestCase {
    func testFakeLocationProviderBuffersAndEmitsScriptedFixes() async {
        let provider = FakeLocationProvider(authorizationStatus: .authorizedWhenInUse)
        let stream = provider.locationUpdates()
        let fixes = [
            CLLocation(latitude: 1.0, longitude: 2.0),
            CLLocation(latitude: 1.1, longitude: 2.1)
        ]
        for fix in fixes {
            provider.emit(fix)
        }
        provider.finishLocations()

        var collected: [CLLocation] = []
        for await location in stream {
            collected.append(location)
        }
        XCTAssertEqual(collected.count, 2)
        XCTAssertEqual(collected.first?.coordinate.latitude ?? 0, 1.0, accuracy: 0.0001)
    }

    func testFakeLocationProviderDeliversFixesToALiveConsumer() async {
        let provider = FakeLocationProvider(authorizationStatus: .authorizedWhenInUse)
        let stream = provider.locationUpdates()
        let collector = Task {
            var out: [CLLocation] = []
            for await location in stream {
                out.append(location)
                if out.count == 2 { break }
            }
            return out
        }
        provider.emit(CLLocation(latitude: 10.0, longitude: 20.0))
        provider.emit(CLLocation(latitude: 11.0, longitude: 21.0))

        let collected = await collector.value
        XCTAssertEqual(collected.count, 2)
        XCTAssertEqual(collected.last?.coordinate.longitude ?? 0, 21.0, accuracy: 0.0001)
    }

    func testFakeLocationProviderTracksAuthorizationRequests() {
        let provider = FakeLocationProvider()
        XCTAssertEqual(provider.authorizationStatus, .notDetermined)
        provider.requestWhenInUseAuthorization()
        provider.requestAlwaysAuthorization()
        XCTAssertEqual(provider.requestWhenInUseCallCount, 1)
        XCTAssertEqual(provider.requestAlwaysCallCount, 1)

        provider.setAuthorization(.authorizedAlways)
        XCTAssertEqual(provider.authorizationStatus, .authorizedAlways)
    }

    func testFakeHealthStoreRecordsSavedWorkout() async throws {
        let store = FakeHealthStore()
        try await store.requestAuthorization()
        XCTAssertEqual(store.workoutAuthorizationStatus(), .authorized)

        let summary = WorkoutSummary(
            startedAt: .now,
            endedAt: .now.addingTimeInterval(1800),
            distanceMeters: 5000,
            activeEnergyKilocalories: 320,
            route: []
        )
        let uuid = try await store.save(summary)
        XCTAssertEqual(store.savedWorkouts.count, 1)
        XCTAssertEqual(uuid, store.nextWorkoutUUID)
    }

    func testFakeHealthStoreSavePropagatesError() async {
        struct SaveFailed: Error {}
        let store = FakeHealthStore()
        store.saveError = SaveFailed()
        let summary = WorkoutSummary(
            startedAt: .now,
            endedAt: .now,
            distanceMeters: 0,
            activeEnergyKilocalories: nil,
            route: []
        )
        do {
            _ = try await store.save(summary)
            XCTFail("save should have thrown")
        } catch {
            XCTAssertTrue(error is SaveFailed)
        }
    }

    func testPermissionStatusFromCoreLocation() {
        XCTAssertEqual(PermissionStatus(CLAuthorizationStatus.notDetermined), .notDetermined)
        XCTAssertEqual(PermissionStatus(CLAuthorizationStatus.denied), .denied)
        XCTAssertEqual(PermissionStatus(CLAuthorizationStatus.restricted), .restricted)
        XCTAssertEqual(PermissionStatus(CLAuthorizationStatus.authorizedAlways), .authorized)
        XCTAssertEqual(PermissionStatus(CLAuthorizationStatus.authorizedWhenInUse), .authorized)
    }

    func testPermissionStatusFromHealthKit() {
        XCTAssertEqual(PermissionStatus(healthKit: .notDetermined), .notDetermined)
        XCTAssertEqual(PermissionStatus(healthKit: .sharingDenied), .denied)
        XCTAssertEqual(PermissionStatus(healthKit: .sharingAuthorized), .authorized)
    }

    func testPermissionStatusHelpers() {
        XCTAssertTrue(PermissionStatus.notDetermined.canRequest)
        XCTAssertFalse(PermissionStatus.denied.canRequest)
        XCTAssertTrue(PermissionStatus.authorized.isAuthorized)
        XCTAssertFalse(PermissionStatus.restricted.isAuthorized)
    }
}

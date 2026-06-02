import CoreLocation
@testable import Stride
import XCTest

/// Integration check for the simulated-run pipeline: the GPX fixture replayed
/// through `ReplayLocationProvider` into the real `RunSessionStore` engine. This
/// is the simulator-side stand-in for a live GPS run (the real `LocationManager`
/// is verified on-device by CJ).
@MainActor
final class ReplayLocationProviderTests: XCTestCase {
    private func fixtureRoute() -> [CLLocation] {
        let bundle = Bundle(for: type(of: self))
        return GPXRoute.points(resource: "run-route", in: bundle).map { point in
            CLLocation(
                coordinate: point.coordinate,
                altitude: point.elevation ?? 0,
                horizontalAccuracy: 5,
                verticalAccuracy: 5,
                course: 0,
                speed: 3,
                timestamp: point.time ?? Date()
            )
        }
    }

    func testReplayDrivesEngineFromGPXFixture() async {
        let route = fixtureRoute()
        XCTAssertEqual(route.count, 20)
        let provider = ReplayLocationProvider(route: route, interval: .milliseconds(2))
        let store = RunSessionStore(locationProvider: provider, distanceUnit: .kilometers)
        store.start()

        for _ in 0 ..< 300 where store.route.count < route.count {
            try? await Task.sleep(for: .milliseconds(10))
        }
        store.stop()

        XCTAssertEqual(store.route.count, route.count, "all replayed fixes should reach the engine")
        XCTAssertGreaterThan(store.distanceMeters, 0)
    }

    func testReplayDeliversNoFixesAfterStop() async {
        let provider = ReplayLocationProvider(
            route: SyntheticRoute.demoRun(pointCount: 20),
            interval: .milliseconds(40)
        )
        let store = RunSessionStore(locationProvider: provider, distanceUnit: .kilometers)
        store.start()
        try? await Task.sleep(for: .milliseconds(50))
        store.stop()
        let countAfterStop = store.route.count

        try? await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(store.route.count, countAfterStop, "no fixes should arrive after stop")
    }
}

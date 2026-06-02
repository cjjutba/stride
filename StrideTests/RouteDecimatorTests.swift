import CoreLocation
@testable import Stride
import XCTest

final class RouteDecimatorTests: XCTestCase {
    private func line(_ count: Int) -> [CLLocationCoordinate2D] {
        (0 ..< count).map { CLLocationCoordinate2D(latitude: Double($0) * 0.0001, longitude: 0) }
    }

    func testShortRouteUnchanged() {
        let route = line(50)
        let result = RouteDecimator.decimate(route, maxCount: 300)
        XCTAssertEqual(result.count, 50)
    }

    func testLongRouteIsCappedToMaxCount() {
        let result = RouteDecimator.decimate(line(5000), maxCount: 300)
        XCTAssertEqual(result.count, 300)
    }

    func testFirstAndLastPointsArePreserved() {
        let route = line(5000)
        let result = RouteDecimator.decimate(route, maxCount: 300)
        XCTAssertEqual(result.first?.latitude, route.first?.latitude)
        XCTAssertEqual(result.last?.latitude, route.last?.latitude)
    }

    func testPointsAreMonotonicAlongTheRoute() {
        let result = RouteDecimator.decimate(line(5000), maxCount: 300)
        let latitudes = result.map(\.latitude)
        XCTAssertEqual(latitudes, latitudes.sorted(), "decimated points keep route order")
    }
}

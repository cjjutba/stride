import CoreLocation
import Foundation
import SwiftData

/// Sample data for SwiftUI previews, screenshots, and UI verification. Not used
/// by the running app, which starts empty.
@MainActor
enum DemoData {
    private static let distancesKm = [5.0, 3.2, 8.0, 4.5, 10.2, 6.1, 7.3, 5.5]
    private static let pacesSecPerKm = [330.0, 360, 312, 345, 300, 336, 318, 342]

    /// Inserts `runCount` varied completed runs spread over recent weeks.
    static func seed(into context: ModelContext, runCount: Int = 6) {
        for index in 0 ..< runCount {
            context.insert(makeSampleRun(index: index))
        }
        try? context.save()
    }

    /// Builds one synthetic run; `index` varies its distance, pace, and date.
    static func makeSampleRun(index: Int) -> Run {
        let distanceKm = distancesKm[index % distancesKm.count]
        let pace = pacesSecPerKm[index % pacesSecPerKm.count]
        let distanceMeters = distanceKm * 1000
        let durationSeconds = distanceKm * pace
        let start = Calendar.current.date(byAdding: .day, value: -index * 3, to: .now) ?? .now

        let run = Run(
            startedAt: start,
            endedAt: start.addingTimeInterval(durationSeconds),
            distanceMeters: distanceMeters,
            durationSeconds: durationSeconds,
            averagePaceSecPerKm: pace,
            elevationGainMeters: 30 + Double(index) * 5,
            activeCalories: distanceKm * 62,
            source: .tracked
        )

        let base = CLLocationCoordinate2D(latitude: 14.5995, longitude: 120.9842)
        let pointCount = 12
        run.route = (0 ..< pointCount).map { step in
            let progress = Double(step) / Double(pointCount - 1)
            return RoutePoint(
                latitude: base.latitude + progress * distanceKm * 0.0009,
                longitude: base.longitude + progress * distanceKm * 0.0006,
                altitudeMeters: 10 + Double(step),
                timestamp: start.addingTimeInterval(progress * durationSeconds),
                speedMetersPerSec: distanceMeters / durationSeconds,
                horizontalAccuracy: 5
            )
        }

        let fullKilometers = max(1, Int(distanceKm))
        run.splits = (1 ... fullKilometers).map { lap in
            let lapPace = pace + Double(lap - fullKilometers / 2) * 3
            return Split(index: lap, distanceMeters: 1000, durationSeconds: lapPace, paceSecPerKm: lapPace)
        }

        return run
    }
}

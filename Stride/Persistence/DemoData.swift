import CoreLocation
import Foundation
import SwiftData

/// Sample data for SwiftUI previews and manual testing. Not used by the running
/// app, which starts empty.
@MainActor
enum DemoData {
    /// Inserts a few completed sample runs (each with a short route and splits).
    static func seed(into context: ModelContext, runCount: Int = 3) {
        for daysAgo in 0 ..< runCount {
            context.insert(makeSampleRun(daysAgo: daysAgo))
        }
        try? context.save()
    }

    /// Builds one synthetic 5 km run dated `daysAgo` days back.
    static func makeSampleRun(daysAgo: Int) -> Run {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        let distanceMeters = 5000.0
        let durationSeconds = 1620.0
        let averagePace = durationSeconds / (distanceMeters / 1000)

        let run = Run(
            startedAt: start,
            endedAt: start.addingTimeInterval(durationSeconds),
            distanceMeters: distanceMeters,
            durationSeconds: durationSeconds,
            averagePaceSecPerKm: averagePace,
            elevationGainMeters: 42,
            activeCalories: 320,
            source: .tracked
        )

        let base = CLLocationCoordinate2D(latitude: 14.5995, longitude: 120.9842)
        run.route = (0 ... 10).map { step in
            RoutePoint(
                latitude: base.latitude + Double(step) * 0.0009,
                longitude: base.longitude + Double(step) * 0.0006,
                altitudeMeters: 10 + Double(step),
                timestamp: start.addingTimeInterval(Double(step) / 10 * durationSeconds),
                speedMetersPerSec: distanceMeters / durationSeconds,
                horizontalAccuracy: 5
            )
        }

        run.splits = (1 ... 5).map { lap in
            // Each demo split is exactly 1 km, so its duration in seconds equals
            // its pace in sec/km. Vary the pace slightly lap-to-lap.
            let paceSecPerKm = averagePace + Double(lap - 3) * 4
            let splitDistanceMeters = 1000.0
            let durationSeconds = paceSecPerKm * (splitDistanceMeters / 1000)
            return Split(
                index: lap,
                distanceMeters: splitDistanceMeters,
                durationSeconds: durationSeconds,
                paceSecPerKm: paceSecPerKm
            )
        }

        return run
    }
}

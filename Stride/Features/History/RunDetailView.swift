import SwiftUI

/// The full record of one run. Summary stats here; the route map and per-split
/// table are added in Task 3.4.
struct RunDetailView: View {
    let run: Run

    private var unit: DistanceUnit {
        .localeDefault
    }

    var body: some View {
        List {
            Section("Summary") {
                LabeledContent("Distance", value: DistanceFormatter.string(meters: run.distanceMeters, unit: unit))
                LabeledContent("Duration", value: DurationFormatter.string(run.durationSeconds))
                LabeledContent(
                    "Avg Pace",
                    value: PaceFormatter.string(secondsPerKilometer: run.averagePaceSecPerKm, unit: unit)
                )
                if let calories = run.activeCalories {
                    LabeledContent("Active Energy", value: "\(Int(calories)) kcal")
                }
                if let elevation = run.elevationGainMeters {
                    LabeledContent("Elevation Gain", value: "\(Int(elevation)) m")
                }
            }
        }
        .navigationTitle(run.startedAt.formatted(date: .abbreviated, time: .shortened))
        .navigationBarTitleDisplayMode(.inline)
    }
}

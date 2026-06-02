import CoreLocation
import SwiftUI

/// The full record of one run: its route on a static map, summary stats, and a
/// per-split table.
struct RunDetailView: View {
    let run: Run
    @Environment(PreferencesStore.self) private var preferences

    private var unit: DistanceUnit {
        preferences.distanceUnit
    }

    private var routeCoordinates: [CLLocationCoordinate2D] {
        RouteDecimator.decimate(run.orderedRoute.map(\.coordinate))
    }

    var body: some View {
        List {
            if routeCoordinates.count >= 2 {
                Section {
                    RunMapView(coordinates: routeCoordinates, showsUserLocation: false)
                        .frame(height: 240)
                        .listRowInsets(EdgeInsets())
                }
            }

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

            if !run.orderedSplits.isEmpty {
                Section("Splits") {
                    splitsHeader
                    ForEach(run.orderedSplits) { split in
                        splitRow(split)
                    }
                }
            }
        }
        .navigationTitle(run.startedAt.formatted(date: .abbreviated, time: .shortened))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var splitsHeader: some View {
        HStack {
            Text("Lap").frame(width: 44, alignment: .leading)
            Text("Pace").frame(maxWidth: .infinity, alignment: .leading)
            Text("Time").frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(StrideColor.secondaryText)
        .accessibilityHidden(true)
    }

    private func splitRow(_ split: Split) -> some View {
        let lapUnit = split.distanceMeters > 1500 ? "mi" : "km"
        return HStack {
            Text("\(split.index)")
                .font(.body.weight(.semibold))
                .frame(width: 44, alignment: .leading)
            Text(PaceFormatter.string(secondsPerKilometer: split.paceSecPerKm, unit: unit))
                .monospacedDigit()
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(DurationFormatter.string(split.durationSeconds))
                .monospacedDigit()
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Lap \(split.index)")
        .accessibilityValue(
            "\(PaceFormatter.string(secondsPerKilometer: split.paceSecPerKm, unit: unit)) per \(lapUnit), "
                + "\(DurationFormatter.string(split.durationSeconds))"
        )
    }
}

#Preview {
    NavigationStack {
        RunDetailView(run: DemoData.makeSampleRun(index: 2))
    }
}

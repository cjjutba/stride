import SwiftUI

/// A summary row for one completed run in the history list.
struct RunRow: View {
    let run: Run
    let unit: DistanceUnit

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(run.startedAt, format: .dateTime.weekday(.wide).month().day().hour().minute())
                .font(.subheadline.weight(.semibold))
            HStack(spacing: Spacing.md) {
                Label(DistanceFormatter.string(meters: run.distanceMeters, unit: unit), systemImage: "ruler")
                Label(DurationFormatter.string(run.durationSeconds), systemImage: "clock")
                Label(
                    PaceFormatter.string(secondsPerKilometer: run.averagePaceSecPerKm, unit: unit),
                    systemImage: "speedometer"
                )
            }
            .font(.caption)
            .foregroundStyle(StrideColor.secondaryText)
            .labelStyle(.titleAndIcon)
        }
        .padding(.vertical, Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}

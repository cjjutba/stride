import ActivityKit
import SwiftUI
import WidgetKit

/// The live run on the lock screen and in the Dynamic Island.
struct RunLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RunActivityAttributes.self) { context in
            LiveActivityLockScreen(context: context)
                .padding()
                .activityBackgroundTint(Color.black.opacity(0.35))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    expandedStat(
                        "Distance",
                        DistanceFormatter.string(meters: context.state.distanceMeters, unit: context.attributes.unit)
                    )
                }
                DynamicIslandExpandedRegion(.trailing) {
                    expandedStat(
                        "Pace",
                        PaceFormatter.string(
                            secondsPerKilometer: context.state.paceSecPerKm,
                            unit: context.attributes.unit
                        )
                    )
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Label("Stride", systemImage: context.state.isPaused ? "pause.circle.fill" : "figure.run")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tint)
                        Spacer()
                        Text(DurationFormatter.string(context.state.movingDuration))
                            .font(.title3.weight(.bold).monospacedDigit())
                    }
                }
            } compactLeading: {
                Image(systemName: context.state.isPaused ? "pause.fill" : "figure.run")
                    .foregroundStyle(.tint)
            } compactTrailing: {
                Text(DistanceFormatter.string(meters: context.state.distanceMeters, unit: context.attributes.unit))
                    .monospacedDigit()
            } minimal: {
                Image(systemName: "figure.run")
                    .foregroundStyle(.tint)
            }
            .keylineTint(StrideColor.accent)
        }
    }

    private func expandedStat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.monospacedDigit())
        }
    }
}

/// The lock-screen presentation of the run Live Activity.
struct LiveActivityLockScreen: View {
    let context: ActivityViewContext<RunActivityAttributes>

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: context.state.isPaused ? "pause.circle.fill" : "figure.run")
                .font(.title.weight(.semibold))
                .foregroundStyle(StrideColor.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text(context.state.isPaused ? "Paused" : "Running")
                    .font(.subheadline.weight(.semibold))
                Text(DurationFormatter.string(context.state.movingDuration))
                    .font(.title.weight(.bold).monospacedDigit())
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(DistanceFormatter.string(meters: context.state.distanceMeters, unit: context.attributes.unit))
                    .font(.headline.monospacedDigit())
                Text(PaceFormatter.string(
                    secondsPerKilometer: context.state.paceSecPerKm,
                    unit: context.attributes.unit
                ))
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
            }
        }
    }
}

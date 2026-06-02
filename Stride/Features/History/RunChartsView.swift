import Charts
import SwiftData
import SwiftUI

/// Weekly mileage bars and a pace-trend line over a selectable period. Each
/// chart is a labelled VoiceOver element with a spoken value summary (the
/// non-visual alternative), plus per-mark audio-graph data.
struct RunChartsView: View {
    let runs: [Run]
    @State private var weeks = 8
    @Environment(PreferencesStore.self) private var preferences

    private var unit: DistanceUnit {
        preferences.distanceUnit
    }

    private var buckets: [WeekBucket] {
        WeeklyStats.buckets(from: runs, weeks: weeks)
    }

    private var pacedBuckets: [WeekBucket] {
        buckets.filter { $0.paceSecPerKm != nil }
    }

    private func weekLabel(_ date: Date) -> String {
        date.formatted(.dateTime.month().day())
    }

    private var mileageSummary: String {
        let active = buckets.filter { $0.distanceMeters > 0 }
        guard !active.isEmpty else { return "No distance recorded in this period." }
        return active
            .map { "\(weekLabel($0.weekStart)): \(DistanceFormatter.string(meters: $0.distanceMeters, unit: unit))" }
            .joined(separator: ", ")
    }

    private var paceSummary: String {
        pacedBuckets
            .map {
                "\(weekLabel($0.weekStart)): \(PaceFormatter.string(secondsPerKilometer: $0.paceSecPerKm, unit: unit))"
            }
            .joined(separator: ", ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Picker("Period", selection: $weeks) {
                Text("4 wks").tag(4)
                Text("8 wks").tag(8)
                Text("12 wks").tag(12)
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Chart period")

            mileageChart
            if !pacedBuckets.isEmpty {
                paceChart
            }
        }
    }

    private var mileageChart: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Weekly Distance (\(unit.abbreviation))")
                .font(.subheadline.weight(.semibold))
            Chart(buckets) { bucket in
                BarMark(
                    x: .value("Week", bucket.weekStart, unit: .weekOfYear),
                    y: .value("Distance", DistanceFormatter.value(meters: bucket.distanceMeters, unit: unit))
                )
                .foregroundStyle(StrideColor.accent)
                .accessibilityLabel(bucket.weekStart.formatted(.dateTime.month().day()))
                .accessibilityValue(DistanceFormatter.string(meters: bucket.distanceMeters, unit: unit))
            }
            .chartXAxis { AxisMarks(values: .stride(by: .weekOfYear)) }
            .frame(height: 160)
            .accessibilityLabel("Weekly distance chart")
            .accessibilityValue(mileageSummary)
        }
    }

    private var paceChart: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Pace Trend")
                .font(.subheadline.weight(.semibold))
            Chart(pacedBuckets) { bucket in
                LineMark(
                    x: .value("Week", bucket.weekStart, unit: .weekOfYear),
                    y: .value("Pace", bucket.paceSecPerKm ?? 0)
                )
                .foregroundStyle(StrideColor.accent)
                .interpolationMethod(.catmullRom)
                PointMark(
                    x: .value("Week", bucket.weekStart, unit: .weekOfYear),
                    y: .value("Pace", bucket.paceSecPerKm ?? 0)
                )
                .foregroundStyle(StrideColor.accent)
                .accessibilityLabel(bucket.weekStart.formatted(.dateTime.month().day()))
                .accessibilityValue(PaceFormatter.string(secondsPerKilometer: bucket.paceSecPerKm, unit: unit))
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let seconds = value.as(Double.self) {
                            Text(PaceFormatter.string(secondsPerKilometer: seconds, unit: unit))
                        }
                    }
                }
            }
            .chartXAxis { AxisMarks(values: .stride(by: .weekOfYear)) }
            .frame(height: 160)
            .accessibilityLabel("Pace trend chart")
            .accessibilityValue(paceSummary)
        }
    }
}

#Preview {
    let container = try? StrideModelContainer.inMemory()
    if let container {
        DemoData.seed(into: container.mainContext, runCount: 8)
        let runs = (try? container.mainContext.fetch(FetchDescriptor<Run>())) ?? []
        return AnyView(RunChartsView(runs: runs).padding())
    }
    return AnyView(EmptyView())
}

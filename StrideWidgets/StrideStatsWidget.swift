import Charts
import SwiftUI
import WidgetKit

/// Home-screen widget showing this week's distance and a quick start, plus a
/// mini weekly chart on the medium size.
struct StrideStatsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "StrideStatsWidget", provider: StatsProvider()) { entry in
            StrideStatsWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Weekly Distance")
        .description("Your distance this week, with a tap to start a run.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct StatsEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetStatsSnapshot
}

struct StatsProvider: TimelineProvider {
    func placeholder(in _: Context) -> StatsEntry {
        StatsEntry(date: .now, snapshot: .empty)
    }

    func getSnapshot(in _: Context, completion: @escaping (StatsEntry) -> Void) {
        completion(StatsEntry(date: .now, snapshot: WidgetStatsStore.load()))
    }

    func getTimeline(in _: Context, completion: @escaping (Timeline<StatsEntry>) -> Void) {
        let entry = StatsEntry(date: .now, snapshot: WidgetStatsStore.load())
        let refresh = Calendar.current.date(byAdding: .hour, value: 3, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }
}

struct StrideStatsWidgetView: View {
    let entry: StatsEntry
    @Environment(\.widgetFamily) private var family

    private var unit: DistanceUnit {
        entry.snapshot.unit
    }

    var body: some View {
        switch family {
        case .systemMedium:
            mediumLayout
        default:
            smallLayout
        }
    }

    private var header: some View {
        Label("This Week", systemImage: "figure.run")
            .font(.caption.weight(.semibold))
            .foregroundStyle(.tint)
    }

    private var distanceText: some View {
        Text(DistanceFormatter.string(meters: entry.snapshot.thisWeekDistanceMeters, unit: unit))
            .font(.system(.title, design: .rounded).weight(.bold))
            .monospacedDigit()
            .minimumScaleFactor(0.7)
            .lineLimit(1)
    }

    private var runCountText: some View {
        Text("\(entry.snapshot.thisWeekRunCount) run\(entry.snapshot.thisWeekRunCount == 1 ? "" : "s")")
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    private var smallLayout: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            header
            Spacer()
            distanceText
            runCountText
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .widgetURL(URL(string: "stride://start"))
    }

    private var mediumLayout: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                header
                Spacer()
                distanceText
                runCountText
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            chart
                .frame(maxWidth: .infinity)
        }
        .frame(maxHeight: .infinity)
        .widgetURL(URL(string: "stride://start"))
    }

    private var chart: some View {
        Chart(Array(entry.snapshot.weeklyDistancesMeters.enumerated()), id: \.offset) { index, meters in
            BarMark(
                x: .value("Week", index),
                y: .value("Distance", DistanceFormatter.value(meters: meters, unit: unit))
            )
            .foregroundStyle(StrideColor.accent)
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
    }
}

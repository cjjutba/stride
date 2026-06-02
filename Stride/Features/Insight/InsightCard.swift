import SwiftUI

/// Renders the weekly AI insight. Shows nothing when unavailable (the charts are
/// the graceful fallback), a spinner while generating, the insight when ready.
struct InsightCard: View {
    let state: InsightViewModel.State

    var body: some View {
        switch state {
        case .unavailable:
            EmptyView()
        case .loading:
            HStack(spacing: Spacing.sm) {
                ProgressView()
                Text("Generating your weekly insight…")
                    .font(.subheadline)
                    .foregroundStyle(StrideColor.secondaryText)
            }
            .padding(.vertical, Spacing.xs)
        case let .loaded(insight):
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Label("Weekly Insight", systemImage: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tint)
                Text(insight.summary)
                    .font(.body)
                ForEach(insight.highlights, id: \.self) { highlight in
                    Label(highlight, systemImage: "checkmark.circle")
                        .font(.caption)
                        .foregroundStyle(StrideColor.secondaryText)
                }
                Text(insight.suggestion)
                    .font(.callout.italic())
                    .foregroundStyle(StrideColor.primaryText)
            }
            .padding(.vertical, Spacing.xs)
            .accessibilityElement(children: .combine)
        case .failed:
            Label("Couldn't generate an insight right now.", systemImage: "exclamationmark.triangle")
                .font(.caption)
                .foregroundStyle(StrideColor.secondaryText)
        }
    }
}

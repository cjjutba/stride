import SwiftUI

/// A labelled numeric readout (e.g. "DISTANCE" / "3.21 km"). Combines into a
/// single VoiceOver element announcing the label and its value.
struct StatTile: View {
    let label: String
    let value: String
    var systemImage: String?

    init(label: String, value: String, systemImage: String? = nil) {
        self.label = label
        self.value = value
        self.systemImage = systemImage
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Label {
                Text(label)
            } icon: {
                if let systemImage {
                    Image(systemName: systemImage)
                }
            }
            .strideStatLabel()
            .labelStyle(.titleAndIcon)

            Text(value)
                .strideStatValue()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .strideCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }
}

#Preview {
    HStack(spacing: Spacing.md) {
        StatTile(label: "Distance", value: "3.21 km", systemImage: "ruler")
        StatTile(label: "Pace", value: "5:24 /km", systemImage: "speedometer")
    }
    .padding()
    .background(StrideColor.groupedBackground)
}

import SwiftUI

/// The app's prominent, full-width call-to-action button style. Large hit
/// target, accent fill, subtle press feedback that respects Reduce Motion.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: Metrics.controlHeight)
            .background(
                StrideColor.accentFill.opacity(isEnabled ? (pressed ? 0.85 : 1) : 0.4),
                in: .rect(cornerRadius: Radius.medium)
            )
            .scaleEffect(reduceMotion ? 1 : (pressed ? 0.98 : 1))
            .animation(.snappy(duration: 0.15), value: pressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    /// Full-width accent call-to-action (e.g. "Start Run").
    static var primary: PrimaryButtonStyle {
        PrimaryButtonStyle()
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        Button("Start Run") {}
            .buttonStyle(.primary)
        Button("Disabled") {}
            .buttonStyle(.primary)
            .disabled(true)
    }
    .padding()
}

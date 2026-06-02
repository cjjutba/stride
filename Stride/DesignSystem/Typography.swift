import SwiftUI

/// Typography helpers built on Dynamic Type so every text style scales with the
/// user's preferred content size. Numeric readouts use monospaced digits so
/// live stats don't jitter as values change.
extension View {
    /// Large numeric readout for live run stats (time / distance / pace).
    func strideStatValue() -> some View {
        font(.system(.largeTitle, design: .rounded).weight(.bold))
            .monospacedDigit()
    }

    /// The small label that captions a stat value.
    func strideStatLabel() -> some View {
        font(.subheadline.weight(.medium))
            .foregroundStyle(StrideColor.secondaryText)
    }

    /// Section / screen heading.
    func strideTitle() -> some View {
        font(.title2.weight(.semibold))
    }
}

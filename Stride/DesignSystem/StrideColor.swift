import SwiftUI
import UIKit

/// Semantic color tokens for Stride.
///
/// Backed by the system's adaptive colors so light/dark mode and increased
/// contrast are handled automatically; the brand accent comes from the asset
/// catalog (`AccentColor`). Reference these tokens rather than raw colors so
/// theming stays centralized.
enum StrideColor {
    /// Brand accent (energetic running orange). Use for tints, icons, and strokes.
    static let accent = Color.accentColor

    /// Deeper accent used as a *fill* behind white text (e.g. the primary
    /// button), so the label clears WCAG AA contrast (>= 4.5:1) in light & dark.
    static let accentFill = Color("AccentFill")

    /// Primary screen background.
    static let background = Color(uiColor: .systemBackground)
    /// Background for grouped/list screens.
    static let groupedBackground = Color(uiColor: .systemGroupedBackground)
    /// Raised surface (cards) on a grouped background.
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)

    /// Primary text.
    static let primaryText = Color.primary
    /// De-emphasized text (labels, captions).
    static let secondaryText = Color.secondary

    /// Hairline separators.
    static let separator = Color(uiColor: .separator)
}

import CoreGraphics

/// Spacing scale on an 8-point grid. Use these instead of magic numbers so the
/// layout stays consistent across the app.
enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

/// Corner radii for cards, buttons, and surfaces.
enum Radius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
}

/// Control sizing metrics. (Named `Metrics` to avoid clashing with SwiftUI's
/// `Layout` protocol.)
enum Metrics {
    /// Minimum height for primary controls — also clears the 44pt tap target.
    static let controlHeight: CGFloat = 52
    /// Apple's minimum recommended tap target.
    static let minTapTarget: CGFloat = 44
}

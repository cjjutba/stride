import SwiftUI

/// A rounded, elevated surface used to group related content.
private struct CardModifier: ViewModifier {
    var padding: CGFloat = Spacing.md

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(StrideColor.cardBackground, in: .rect(cornerRadius: Radius.large))
    }
}

extension View {
    /// Wraps the view in a padded, rounded card surface.
    func strideCard(padding: CGFloat = Spacing.md) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

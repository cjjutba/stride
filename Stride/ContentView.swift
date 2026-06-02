import SwiftUI

/// Placeholder shell for Task 1.1 (a blank, buildable app).
///
/// The real tab/navigation structure (Run · History · Settings) is built in
/// Task 1.2, and the design system replaces these ad-hoc styles.
struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "figure.run")
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(.tint)
            Text("Stride")
                .font(.largeTitle.bold())
            Text("Private, on-device run tracking")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Stride — private, on-device run tracking")
    }
}

#Preview {
    ContentView()
}

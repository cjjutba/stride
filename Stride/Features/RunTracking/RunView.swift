import SwiftUI

/// Placeholder for the live run screen (built in Phase 2). For now it presents
/// the entry point so the shell is navigable.
struct RunView: View {
    @ScaledMetric(relativeTo: .largeTitle) private var heroSize: CGFloat = 64

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.lg) {
                Spacer()
                Image(systemName: "figure.run")
                    .font(.system(size: heroSize, weight: .semibold))
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
                Text("Ready to run")
                    .strideTitle()
                Text("Live GPS tracking arrives in Phase 2.")
                    .font(.subheadline)
                    .foregroundStyle(StrideColor.secondaryText)
                    .multilineTextAlignment(.center)
                Spacer()
                Button("Start Run") {}
                    .buttonStyle(.primary)
                    .disabled(true)
            }
            .padding()
            .navigationTitle("Run")
        }
    }
}

#Preview {
    RunView()
}

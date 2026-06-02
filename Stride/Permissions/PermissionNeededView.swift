import SwiftUI
import UIKit

/// A reusable "permission needed" screen for any gated feature. Renders the
/// right call to action for each authorization state: ask the system for
/// not-determined, deep-link to Settings for denied, and explain for restricted.
struct PermissionNeededView: View {
    let title: String
    let message: String
    let systemImage: String
    let status: PermissionStatus
    /// Invoked when the user taps "Allow Access" while status is `.notDetermined`.
    var onRequest: (() -> Void)?

    @Environment(\.openURL) private var openURL

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            Text(message)
        } actions: {
            actionButton
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        switch status {
        case .notDetermined:
            Button("Allow Access") { onRequest?() }
                .buttonStyle(.borderedProminent)
                .tint(StrideColor.accentFill)
        case .denied:
            Button("Open Settings") { openSettings() }
                .buttonStyle(.borderedProminent)
                .tint(StrideColor.accentFill)
        case .restricted, .authorized:
            EmptyView()
        }
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(url)
    }
}

#Preview("Not determined") {
    PermissionNeededView(
        title: "Location Access",
        message: "Stride needs your location to track your run's distance, pace, and route.",
        systemImage: "location.slash",
        status: .notDetermined,
        onRequest: {}
    )
}

#Preview("Denied") {
    PermissionNeededView(
        title: "Location Access",
        message: "Turn on location access in Settings so Stride can track your runs.",
        systemImage: "location.slash",
        status: .denied
    )
}

#Preview("Restricted") {
    PermissionNeededView(
        title: "Location Access",
        message: "Location access is restricted on this device and can't be enabled.",
        systemImage: "location.slash",
        status: .restricted
    )
}

import SwiftUI
import UIKit

/// The live run screen: start / pause / resume / stop with large, accessible
/// live stats. Gated behind location permission. Backed by the injected
/// `RunSessionStore`.
struct RunView: View {
    @Environment(RunSessionStore.self) private var session
    @State private var showStopConfirmation = false
    @ScaledMetric(relativeTo: .largeTitle) private var timeSize: CGFloat = 64
    @ScaledMetric(relativeTo: .title) private var distanceSize: CGFloat = 40

    /// Drives the ticking clock between location fixes.
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Run")
        }
        .onReceive(tick) { _ in
            if session.state == .active { session.refresh() }
        }
        .onChange(of: session.state) { _, newState in
            UIApplication.shared.isIdleTimerDisabled = (newState == .active)
        }
        // Re-arm on appear so the screen stays awake when returning to the tab
        // mid-run (onChange doesn't fire if the state didn't change while away).
        .onAppear { UIApplication.shared.isIdleTimerDisabled = (session.state == .active) }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .sensoryFeedback(.impact, trigger: session.state)
    }

    @ViewBuilder
    private var content: some View {
        switch PermissionStatus(session.authorizationStatus) {
        case .authorized:
            runContent
        case .notDetermined:
            PermissionNeededView(
                title: "Location Access",
                message: "Stride needs your location to track your run's distance, pace, and route.",
                systemImage: "location.fill.viewfinder",
                status: .notDetermined,
                onRequest: { session.requestAuthorization() }
            )
        case .denied:
            PermissionNeededView(
                title: "Location Access",
                message: "Turn on location access in Settings so Stride can track your runs.",
                systemImage: "location.slash",
                status: .denied
            )
        case .restricted:
            PermissionNeededView(
                title: "Location Access",
                message: "Location access is restricted on this device and can't be enabled.",
                systemImage: "location.slash",
                status: .restricted
            )
        }
    }

    private var runContent: some View {
        VStack(spacing: Spacing.lg) {
            timeDisplay
            distanceDisplay
            paceRow
            Spacer()
            controls
        }
        .padding()
    }

    private var timeDisplay: some View {
        VStack(spacing: Spacing.xs) {
            Text("Time").strideStatLabel()
            Text(DurationFormatter.string(session.movingDuration))
                .font(.system(size: timeSize, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Elapsed time")
        .accessibilityValue(DurationFormatter.string(session.movingDuration))
        .accessibilityAddTraits(.updatesFrequently)
    }

    private var distanceDisplay: some View {
        VStack(spacing: Spacing.xs) {
            Text("Distance").strideStatLabel()
            Text(DistanceFormatter.string(meters: session.distanceMeters, unit: session.distanceUnit))
                .font(.system(size: distanceSize, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Distance")
        .accessibilityValue(DistanceFormatter.string(meters: session.distanceMeters, unit: session.distanceUnit))
        .accessibilityAddTraits(.updatesFrequently)
    }

    private var paceRow: some View {
        HStack(spacing: Spacing.md) {
            StatTile(
                label: "Pace",
                value: PaceFormatter.string(
                    secondsPerKilometer: session.currentPaceSecPerKm,
                    unit: session.distanceUnit
                ),
                systemImage: "speedometer"
            )
            .accessibilityAddTraits(.updatesFrequently)
            StatTile(
                label: "Avg Pace",
                value: PaceFormatter.string(
                    secondsPerKilometer: session.averagePaceSecPerKm,
                    unit: session.distanceUnit
                ),
                systemImage: "chart.line.flattop"
            )
            .accessibilityAddTraits(.updatesFrequently)
        }
    }

    @ViewBuilder
    private var controls: some View {
        switch session.state {
        case .idle, .stopped:
            Button("Start Run") { session.start() }
                .buttonStyle(.primary)
                .accessibilityIdentifier("startRunButton")
        case .active:
            HStack(spacing: Spacing.md) {
                Button("Pause") { session.pause() }
                    .buttonStyle(.primary)
                    .accessibilityIdentifier("pauseRunButton")
                stopButton
            }
        case .paused:
            HStack(spacing: Spacing.md) {
                Button("Resume") { session.resume() }
                    .buttonStyle(.primary)
                    .accessibilityIdentifier("resumeRunButton")
                stopButton
            }
        }
    }

    private var stopButton: some View {
        Button("Stop", role: .destructive) { showStopConfirmation = true }
            .buttonStyle(.bordered)
            .tint(.red)
            .frame(maxWidth: .infinity, minHeight: Metrics.controlHeight)
            .accessibilityIdentifier("stopRunButton")
            .confirmationDialog("End this run?", isPresented: $showStopConfirmation, titleVisibility: .visible) {
                Button("End Run", role: .destructive) { session.stop() }
                Button("Keep Running", role: .cancel) {}
            }
    }
}

#Preview {
    RunView()
        .environment(RunSessionStore(locationProvider: ReplayLocationProvider(route: SyntheticRoute.demoRun())))
}

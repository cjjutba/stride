import SwiftUI
import UIKit

/// The live run screen: start / pause / resume / stop with large, accessible
/// live stats. Gated behind location permission. Backed by the injected
/// `RunSessionStore`.
struct RunView: View {
    @Environment(RunSessionStore.self) private var session
    @Environment(RunRecorder.self) private var recorder
    @Environment(HealthSyncService.self) private var healthSync
    @Environment(LiveActivityController.self) private var liveActivity
    @Environment(PreferencesStore.self) private var preferences
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var showStopConfirmation = false
    @State private var recoveredRun: Run?
    @State private var didCheckRecovery = false
    @State private var liveActivityTicks = 0
    @ScaledMetric(relativeTo: .largeTitle) private var timeSize: CGFloat = 64

    /// Drives the ticking clock between location fixes.
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Run")
        }
        .task { checkForInterruptedRun() }
        .alert("Resume your unfinished run?", isPresented: showRecoveryAlert, presenting: recoveredRun) { run in
            Button("Resume") {
                session.restore(from: run)
                recorder.adopt(run)
                recoveredRun = nil
            }
            Button("Discard", role: .destructive) {
                recorder.discardInProgressRun()
                recoveredRun = nil
            }
        } message: { _ in
            Text("Stride found a run that was interrupted. Resume tracking it or discard it.")
        }
        .onReceive(tick) { _ in
            guard session.state == .active else { return }
            session.refresh()
            liveActivityTicks += 1
            if liveActivityTicks >= 2 { // throttle Live Activity pushes to ~2s
                liveActivityTicks = 0
                Task { await liveActivity.update(from: session) }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Flush a checkpoint the moment we background, before iOS may suspend.
            if phase == .background, session.state == .active || session.state == .paused {
                recorder.checkpoint(session)
            }
        }
        .onChange(of: session.state) { _, newState in
            UIApplication.shared.isIdleTimerDisabled = (newState == .active)
            switch newState {
            case .active:
                liveActivity.start(unit: session.distanceUnit, startedAt: session.startedAt ?? Date())
                Task { await liveActivity.update(from: session) }
            case .paused:
                Task { await liveActivity.update(from: session) }
            case .stopped:
                Task { await liveActivity.end() }
            case .idle:
                break
            }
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
        VStack(spacing: Spacing.md) {
            timeDisplay
            RunMapView(coordinates: RouteDecimator.decimate(session.route.map(\.coordinate)))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: Radius.large))
            statsRow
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

    private var statsRow: some View {
        HStack(spacing: 0) {
            stat("Distance", DistanceFormatter.string(meters: session.distanceMeters, unit: session.distanceUnit))
            Divider().frame(height: 36)
            stat(
                "Pace",
                PaceFormatter.string(secondsPerKilometer: session.currentPaceSecPerKm, unit: session.distanceUnit)
            )
            Divider().frame(height: 36)
            stat(
                "Avg Pace",
                PaceFormatter.string(secondsPerKilometer: session.averagePaceSecPerKm, unit: session.distanceUnit)
            )
        }
        .padding(.vertical, Spacing.sm)
        .strideCard(padding: Spacing.sm)
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(spacing: Spacing.xs) {
            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
            Text(label)
                .font(.caption)
                .foregroundStyle(StrideColor.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value)
        .accessibilityAddTraits(.updatesFrequently)
    }

    @ViewBuilder
    private var controls: some View {
        switch session.state {
        case .idle, .stopped:
            Button("Start Run") {
                session.distanceUnit = preferences.distanceUnit
                session.start()
            }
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
                Button("End Run", role: .destructive) {
                    session.stop()
                    if let run = recorder.finish(session) {
                        Task { await healthSync.sync(run) }
                    }
                    WidgetUpdater.refresh(modelContext: modelContext)
                }
                Button("Keep Running", role: .cancel) {}
            }
    }

    private var showRecoveryAlert: Binding<Bool> {
        Binding(get: { recoveredRun != nil }, set: { if !$0 { recoveredRun = nil } })
    }

    /// On first appearance, surface any run interrupted by a crash / force-quit.
    private func checkForInterruptedRun() {
        guard !didCheckRecovery, session.state == .idle else { return }
        didCheckRecovery = true
        recoveredRun = recorder.recoverInProgressRun()
    }
}

#Preview {
    RunView()
        .environment(RunSessionStore(locationProvider: ReplayLocationProvider(route: SyntheticRoute.demoRun())))
}

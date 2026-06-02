@preconcurrency import ActivityKit
import Foundation
import OSLog

/// Starts, updates, and ends the run Live Activity (lock screen + Dynamic
/// Island) from the live session. A no-op when Live Activities are disabled.
@MainActor
@Observable
final class LiveActivityController {
    private var activity: Activity<RunActivityAttributes>?
    private let logger = Logger(subsystem: "com.cjjutba.stride", category: "live-activity")

    var areActivitiesEnabled: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    func start(unit: DistanceUnit, startedAt: Date) {
        guard areActivitiesEnabled, activity == nil else { return }
        let attributes = RunActivityAttributes(startedAt: startedAt, unit: unit)
        let state = RunActivityAttributes.ContentState(
            distanceMeters: 0,
            movingDuration: 0,
            paceSecPerKm: nil,
            isPaused: false
        )
        do {
            activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil)
            )
        } catch {
            logger.error("Failed to start Live Activity: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Pushes the current session state to the Live Activity (throttled by the
    /// caller). Starts one if a run is active but no activity exists yet.
    func update(from session: RunSessionStore) async {
        if activity == nil, session.state == .active || session.state == .paused {
            start(unit: session.distanceUnit, startedAt: session.startedAt ?? Date())
        }
        guard let activity else { return }
        let state = RunActivityAttributes.ContentState(
            distanceMeters: session.distanceMeters,
            movingDuration: session.movingDuration,
            paceSecPerKm: session.currentPaceSecPerKm,
            isPaused: session.state == .paused
        )
        await activity.update(ActivityContent(state: state, staleDate: nil))
    }

    func end() async {
        guard let activity else { return }
        await activity.end(nil, dismissalPolicy: .immediate)
        self.activity = nil
    }
}

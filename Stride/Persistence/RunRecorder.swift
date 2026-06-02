import CoreLocation
import Foundation
import OSLog
import SwiftData

/// Persists a live run into SwiftData: periodic checkpoints of the in-progress
/// run (so a crash / force-quit doesn't lose it) and a final save on stop. Also
/// finds and discards a recovered in-progress run on next launch.
///
/// Route points are appended incrementally (only the new ones since the last
/// checkpoint) per the `data-model.md` perf note.
@MainActor
@Observable
final class RunRecorder {
    private let modelContext: ModelContext
    private let logger = Logger(subsystem: "com.cjjutba.stride", category: "recorder")
    private var activeRun: Run?
    private var checkpointedPointCount = 0

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    /// Creates or updates the in-progress `Run` from the live session.
    func checkpoint(_ session: RunSessionStore) {
        guard session.state == .active || session.state == .paused,
              let startedAt = session.startedAt
        else { return }
        let run = ensureActiveRun(startedAt: startedAt)
        updateSummary(run, from: session)
        appendNewRoutePoints(run, from: session)
        save()
    }

    /// Finalizes and saves the completed run, returning it.
    @discardableResult
    func finish(_ session: RunSessionStore) -> Run? {
        guard let startedAt = session.startedAt, let endedAt = session.endedAt else { return nil }
        let run = ensureActiveRun(startedAt: startedAt)
        updateSummary(run, from: session)
        appendNewRoutePoints(run, from: session)
        run.endedAt = endedAt
        run.splits = session.splits.map(Split.init(from:))
        do {
            try modelContext.save()
        } catch {
            // Keep the in-progress run (don't clear) so it stays recoverable on
            // next launch rather than vanishing silently.
            logger
                .error("Final run save failed; keeping it recoverable: \(error.localizedDescription, privacy: .public)")
            return nil
        }
        let completed = run
        clearActive()
        return completed
    }

    /// The most recent in-progress run, if a previous session was interrupted.
    func recoverInProgressRun() -> Run? {
        var descriptor = FetchDescriptor<Run>(
            predicate: #Predicate { $0.endedAt == nil },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try? modelContext.fetch(descriptor).first
    }

    /// Adopts a recovered run so subsequent checkpoints update it rather than
    /// creating a new row (used when the user resumes after a crash).
    func adopt(_ run: Run) {
        activeRun = run
        checkpointedPointCount = run.route.count
    }

    /// Deletes the recovered in-progress run (user chose to discard it).
    func discardInProgressRun() {
        guard let run = recoverInProgressRun() else { return }
        if activeRun?.id == run.id { clearActive() }
        modelContext.delete(run)
        save()
    }

    // MARK: - Helpers

    private func ensureActiveRun(startedAt: Date) -> Run {
        if let activeRun { return activeRun }
        let run = Run(startedAt: startedAt, source: .tracked)
        modelContext.insert(run)
        activeRun = run
        checkpointedPointCount = 0
        return run
    }

    private func updateSummary(_ run: Run, from session: RunSessionStore) {
        run.distanceMeters = session.distanceMeters
        run.durationSeconds = session.movingDuration
        run.averagePaceSecPerKm = session.averagePaceSecPerKm ?? 0
    }

    private func appendNewRoutePoints(_ run: Run, from session: RunSessionStore) {
        // Clamp defensively: if the engine's route shrank (a new run started
        // without the recorder being cleared), resync rather than crash.
        let start = min(checkpointedPointCount, session.route.count)
        if session.route.count > start {
            for location in session.route[start...] {
                run.route.append(RoutePoint(from: location))
            }
        }
        checkpointedPointCount = session.route.count
    }

    private func clearActive() {
        activeRun = nil
        checkpointedPointCount = 0
    }

    private func save() {
        guard modelContext.hasChanges else { return }
        try? modelContext.save()
    }
}

extension RoutePoint {
    /// Builds a route point from a CoreLocation fix (negative accuracies mean
    /// "unavailable", so they map to nil).
    convenience init(from location: CLLocation) {
        self.init(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            altitudeMeters: location.verticalAccuracy >= 0 ? location.altitude : nil,
            timestamp: location.timestamp,
            speedMetersPerSec: location.speed >= 0 ? location.speed : nil,
            horizontalAccuracy: location.horizontalAccuracy >= 0 ? location.horizontalAccuracy : nil
        )
    }

    /// Reconstructs a `CLLocation` for re-seeding the engine on crash recovery.
    var asCLLocation: CLLocation {
        CLLocation(
            coordinate: coordinate,
            altitude: altitudeMeters ?? 0,
            horizontalAccuracy: horizontalAccuracy ?? 5,
            verticalAccuracy: altitudeMeters == nil ? -1 : 5,
            course: -1,
            speed: speedMetersPerSec ?? -1,
            timestamp: timestamp
        )
    }
}

extension Split {
    /// Builds a persisted split from the engine's value-type split.
    convenience init(from data: SplitData) {
        self.init(
            index: data.index,
            distanceMeters: data.distanceMeters,
            durationSeconds: data.durationSeconds,
            paceSecPerKm: data.paceSecPerKm
        )
    }
}

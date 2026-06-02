import CoreLocation
import Foundation
import Observation

/// The live-run engine. Fed a stream of locations through `LocationProviding`,
/// it accumulates distance, moving time, pace, the route, and splits, and drives
/// the run state machine. It has no dependency on the concrete `CLLocationManager`
/// and no clock of its own (time comes from an injected `now`), so its math is
/// fully unit-testable with scripted sequences.
///
/// Threading: `@MainActor` — it backs SwiftUI views and `ModelContext` is
/// main-actor bound. The location stream is consumed on the main actor.
@MainActor
@Observable
final class RunSessionStore {
    enum State: Equatable {
        case idle, active, paused, stopped
    }

    // MARK: - Observable output

    private(set) var state: State = .idle
    private(set) var distanceMeters: Double = 0
    private(set) var movingDuration: TimeInterval = 0
    /// Pace over a recent window, seconds per kilometer; `nil` until there's
    /// enough recent movement to be meaningful.
    private(set) var currentPaceSecPerKm: Double?
    /// Average pace over the whole run, seconds per kilometer; `nil` until any
    /// distance is covered.
    private(set) var averagePaceSecPerKm: Double?
    private(set) var route: [CLLocation] = []
    private(set) var splits: [SplitData] = []
    private(set) var startedAt: Date?
    private(set) var endedAt: Date?
    /// The current location authorization status, observed live so the run
    /// screen can show the right permission state.
    private(set) var authorizationStatus: CLAuthorizationStatus

    /// Unit preference, which sets the split length (km vs mile).
    var distanceUnit: DistanceUnit

    /// Invoked every `checkpointEveryNFixes` accepted fixes so a recorder can
    /// persist the in-progress run. Driven by location ingestion (not a UI timer),
    /// so it keeps checkpointing while the app is backgrounded / screen-locked.
    var onCheckpoint: ((RunSessionStore) -> Void)?

    /// Invoked each time a split (km/mile) completes — drives milestone alerts.
    var onSplit: ((SplitData) -> Void)?

    // MARK: - Dependencies & tuning

    private let locationProvider: LocationProviding
    private let now: () -> Date
    /// Reject fixes worse than this horizontal accuracy (meters), and treat <= 0
    /// (an invalid fix) as unusable.
    private let maxHorizontalAccuracy: CLLocationAccuracy
    /// Ignore segments shorter than this (meters) so stationary GPS jitter doesn't
    /// inflate distance.
    private let minimumSegmentMeters: CLLocationDistance
    /// Reject fixes implying a speed above this (m/s) as GPS glitches.
    private let maxPlausibleSpeed: CLLocationSpeed
    /// Window (seconds of moving time) for the "current pace" estimate.
    private let currentPaceWindow: TimeInterval
    /// Fire `onCheckpoint` every this many accepted fixes.
    private let checkpointEveryNFixes: Int

    // MARK: - Internal accounting

    private var committedActiveTime: TimeInterval = 0
    private var segmentStart: Date?
    private var lastAcceptedLocation: CLLocation?
    private var distanceAtLastSplit: Double = 0
    private var movingTimeAtLastSplit: TimeInterval = 0
    /// Split length locked in at `start()` so a mid-run unit change can't corrupt
    /// split computation (splits honor the unit at the time of recording).
    private var activeSplitDistanceMeters: Double = 1000
    private var paceSamples: [(distance: Double, time: TimeInterval)] = []
    private var fixesSinceCheckpoint = 0
    private var locationTask: Task<Void, Never>?
    private var authorizationTask: Task<Void, Never>?

    init(
        locationProvider: LocationProviding,
        distanceUnit: DistanceUnit = .localeDefault,
        maxHorizontalAccuracy: CLLocationAccuracy = 25,
        minimumSegmentMeters: CLLocationDistance = 1,
        maxPlausibleSpeed: CLLocationSpeed = 15,
        currentPaceWindow: TimeInterval = 20,
        checkpointEveryNFixes: Int = 10,
        now: @escaping () -> Date = { Date() }
    ) {
        self.locationProvider = locationProvider
        self.distanceUnit = distanceUnit
        self.maxHorizontalAccuracy = maxHorizontalAccuracy
        self.minimumSegmentMeters = minimumSegmentMeters
        self.maxPlausibleSpeed = maxPlausibleSpeed
        self.currentPaceWindow = currentPaceWindow
        self.checkpointEveryNFixes = checkpointEveryNFixes
        self.now = now
        authorizationStatus = locationProvider.authorizationStatus
        observeAuthorization()
    }

    /// Requests location permission (the system prompt). Background tracking is
    /// then escalated to "always" when a run actually starts.
    func requestAuthorization() {
        locationProvider.requestWhenInUseAuthorization()
    }

    private func observeAuthorization() {
        let stream = locationProvider.authorizationUpdates()
        authorizationTask = Task { [weak self] in
            for await status in stream {
                self?.authorizationStatus = status
            }
        }
    }

    // MARK: - Controls

    /// Begins a fresh run.
    func start() {
        guard state == .idle || state == .stopped else { return }
        reset()
        activeSplitDistanceMeters = distanceUnit.splitDistanceMeters
        let timestamp = now()
        startedAt = timestamp
        segmentStart = timestamp
        state = .active
        locationProvider.startUpdates()
        // Escalate to "always" so tracking survives backgrounding / screen-lock.
        if authorizationStatus == .authorizedWhenInUse {
            locationProvider.requestAlwaysAuthorization()
        }
        subscribeToLocations()
    }

    /// Pauses the run: time and distance stop accumulating.
    func pause() {
        guard state == .active else { return }
        commitActiveSegment()
        state = .paused
        // Don't bridge the paused gap as distance or stale pace.
        lastAcceptedLocation = nil
        paceSamples.removeAll()
        currentPaceSecPerKm = nil
        updateDerived()
    }

    /// Resumes a paused run.
    func resume() {
        guard state == .paused else { return }
        segmentStart = now()
        state = .active
        updateDerived()
    }

    /// Stops the run and finalizes its totals.
    func stop() {
        guard state == .active || state == .paused else { return }
        if state == .active { commitActiveSegment() }
        endedAt = now()
        state = .stopped
        locationProvider.stopUpdates()
        locationTask?.cancel()
        locationTask = nil
        updateDerived()
    }

    /// Recomputes time-derived values (moving duration, average pace). The live UI
    /// calls this on a timer so the clock ticks between location fixes.
    func refresh() {
        updateDerived()
    }

    /// Re-seeds the engine from a persisted (interrupted) run, leaving it paused
    /// so the user can resume — crash recovery (Task 3.1). The recovery gap isn't
    /// bridged: the first fix after resuming seeds a fresh reference.
    func restore(from run: Run) {
        reset()
        activeSplitDistanceMeters = distanceUnit.splitDistanceMeters
        startedAt = run.startedAt
        distanceMeters = run.distanceMeters
        committedActiveTime = run.durationSeconds
        movingDuration = run.durationSeconds
        route = run.orderedRoute.map(\.asCLLocation)
        lastAcceptedLocation = nil
        splits = run.orderedSplits.map {
            SplitData(
                index: $0.index,
                distanceMeters: $0.distanceMeters,
                durationSeconds: $0.durationSeconds,
                paceSecPerKm: $0.paceSecPerKm
            )
        }
        // Derive from the actual split distances (unit-independent) rather than
        // assuming the live unit matches the run's recording unit.
        distanceAtLastSplit = run.orderedSplits.reduce(0) { $0 + $1.distanceMeters }
        movingTimeAtLastSplit = movingDuration
        averagePaceSecPerKm = distanceMeters > 0 ? movingDuration / (distanceMeters / 1000) : nil
        state = .paused
        locationProvider.startUpdates()
        subscribeToLocations()
    }

    // MARK: - Ingestion

    private func subscribeToLocations() {
        let stream = locationProvider.locationUpdates()
        // This task inherits the store's main-actor isolation, so `ingest` is a
        // synchronous same-actor call; `for await` just suspends on the stream.
        locationTask = Task { [weak self] in
            for await location in stream {
                self?.ingest(location)
            }
        }
    }

    /// Processes a single location fix. Internal so tests can drive scripted
    /// sequences deterministically without the async stream.
    func ingest(_ location: CLLocation) {
        guard state == .active, isAcceptable(location) else { return }

        if let last = lastAcceptedLocation {
            let segment = GeoMath.haversineMeters(from: last.coordinate, to: location.coordinate)
            let deltaTime = location.timestamp.timeIntervalSince(last.timestamp)
            // A duplicate or out-of-order timestamp is itself a glitch (and can't
            // yield a valid speed) — drop it without advancing the reference.
            guard deltaTime > 0 else { return }
            if segment / deltaTime > maxPlausibleSpeed { return }
            if segment < minimumSegmentMeters { return }
            distanceMeters += segment
        }

        lastAcceptedLocation = location
        route.append(location)
        updateDerived()
        updateCurrentPace()
        updateSplits()

        fixesSinceCheckpoint += 1
        if fixesSinceCheckpoint >= checkpointEveryNFixes {
            fixesSinceCheckpoint = 0
            onCheckpoint?(self)
        }
    }

    // MARK: - Derived values

    private func isAcceptable(_ location: CLLocation) -> Bool {
        location.horizontalAccuracy > 0 && location.horizontalAccuracy <= maxHorizontalAccuracy
    }

    private func commitActiveSegment() {
        guard let segmentStart else { return }
        committedActiveTime += now().timeIntervalSince(segmentStart)
        self.segmentStart = nil
    }

    private func updateDerived() {
        if state == .active, let segmentStart {
            movingDuration = committedActiveTime + now().timeIntervalSince(segmentStart)
        } else {
            movingDuration = committedActiveTime
        }
        averagePaceSecPerKm = distanceMeters > 0 ? movingDuration / (distanceMeters / 1000) : nil
    }

    private func updateCurrentPace() {
        paceSamples.append((distance: distanceMeters, time: movingDuration))
        // Drop samples outside the trailing window.
        while let first = paceSamples.first, movingDuration - first.time > currentPaceWindow {
            paceSamples.removeFirst()
        }
        guard let first = paceSamples.first, let last = paceSamples.last else {
            currentPaceSecPerKm = nil
            return
        }
        let windowDistance = last.distance - first.distance
        let windowTime = last.time - first.time
        currentPaceSecPerKm = (windowDistance > 0 && windowTime > 0)
            ? windowTime / (windowDistance / 1000)
            : nil
    }

    private func updateSplits() {
        let splitDistance = activeSplitDistanceMeters
        while distanceMeters - distanceAtLastSplit >= splitDistance {
            distanceAtLastSplit += splitDistance
            let lapTime = movingDuration - movingTimeAtLastSplit
            movingTimeAtLastSplit = movingDuration
            let pace = lapTime / (splitDistance / 1000)
            let split = SplitData(
                index: splits.count + 1,
                distanceMeters: splitDistance,
                durationSeconds: lapTime,
                paceSecPerKm: pace
            )
            splits.append(split)
            onSplit?(split)
        }
    }

    private func reset() {
        state = .idle
        distanceMeters = 0
        movingDuration = 0
        currentPaceSecPerKm = nil
        averagePaceSecPerKm = nil
        route.removeAll()
        splits.removeAll()
        startedAt = nil
        endedAt = nil
        committedActiveTime = 0
        segmentStart = nil
        lastAcceptedLocation = nil
        distanceAtLastSplit = 0
        movingTimeAtLastSplit = 0
        paceSamples.removeAll()
        fixesSinceCheckpoint = 0
    }
}

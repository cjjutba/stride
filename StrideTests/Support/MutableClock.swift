import Foundation

/// A controllable clock for deterministic time-based tests. Pass `clock.now` as
/// the `RunSessionStore`'s time source and advance it explicitly.
final class MutableClock {
    private(set) var date: Date

    init(_ date: Date = Date(timeIntervalSince1970: 0)) {
        self.date = date
    }

    func advance(by seconds: TimeInterval) {
        date = date.addingTimeInterval(seconds)
    }

    func now() -> Date {
        date
    }
}

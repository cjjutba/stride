import Foundation

/// One week's aggregated running totals.
struct WeekBucket: Identifiable {
    let weekStart: Date
    let distanceMeters: Double
    let movingSeconds: Double

    var id: Date {
        weekStart
    }

    /// Distance-weighted average pace for the week, seconds per kilometer.
    var paceSecPerKm: Double? {
        distanceMeters > 0 ? movingSeconds / (distanceMeters / 1000) : nil
    }
}

/// Aggregates runs into the most recent `weeks` calendar weeks (oldest first),
/// including empty weeks so charts have a stable x-axis. Pure and testable.
enum WeeklyStats {
    static func buckets(
        from runs: [Run],
        weeks: Int,
        calendar: Calendar = .current,
        now: Date = .now
    ) -> [WeekBucket] {
        guard weeks > 0, let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start else {
            return []
        }

        var weekStarts: [Date] = []
        var totals: [Date: (distance: Double, time: Double)] = [:]
        for offset in stride(from: weeks - 1, through: 0, by: -1) {
            guard let start = calendar.date(byAdding: .weekOfYear, value: -offset, to: currentWeekStart)
            else { continue }
            weekStarts.append(start)
            totals[start] = (0, 0)
        }

        for run in runs {
            guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: run.startedAt)?.start,
                  var entry = totals[weekStart]
            else { continue }
            entry.distance += run.distanceMeters
            entry.time += run.durationSeconds
            totals[weekStart] = entry
        }

        return weekStarts.map { start in
            let entry = totals[start] ?? (0, 0)
            return WeekBucket(weekStart: start, distanceMeters: entry.distance, movingSeconds: entry.time)
        }
    }
}

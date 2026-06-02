import Foundation

/// How a run was recorded.
enum RunSource: String, Codable, CaseIterable {
    /// Recorded live via GPS tracking.
    case tracked
    /// Entered or imported manually.
    case manual
}

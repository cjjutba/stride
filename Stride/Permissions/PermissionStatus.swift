import Foundation

/// A framework-agnostic view of an authorization state, so the UI can handle
/// permissions uniformly whether they come from CoreLocation or HealthKit.
enum PermissionStatus: Equatable {
    /// The user hasn't been asked yet.
    case notDetermined
    /// The user explicitly denied access.
    case denied
    /// Access is unavailable due to restrictions (e.g. parental controls); the
    /// user can't change it from Settings.
    case restricted
    /// Access is granted.
    case authorized

    /// Whether the app can proceed with the gated feature.
    var isAuthorized: Bool {
        self == .authorized
    }

    /// Whether asking again will show the system prompt (vs. needing Settings).
    var canRequest: Bool {
        self == .notDetermined
    }
}

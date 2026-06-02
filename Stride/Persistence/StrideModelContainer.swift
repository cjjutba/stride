import Foundation
import OSLog
import SwiftData

/// Builds the app's SwiftData `ModelContainer`.
///
/// Resilient by design: if the on-disk store can't be opened (e.g. a failed
/// migration), the app falls back to an in-memory store and logs the error so it
/// still launches rather than crashing. `inMemory()` gives tests and previews an
/// isolated store.
enum StrideModelContainer {
    /// Every persisted model type in the app.
    static let schema = Schema([
        Run.self,
        RoutePoint.self,
        Split.self,
        Preferences.self
    ])

    private static let logger = Logger(subsystem: "com.cjjutba.stride", category: "persistence")

    /// The shared, on-disk container used by the running app.
    static let shared: ModelContainer = makeShared()

    private static func makeShared() -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            logger.error("Persistent store unavailable, falling back to in-memory: \(error, privacy: .public)")
            do {
                return try inMemory()
            } catch {
                // Unreachable in practice: an in-memory store failing means the
                // framework itself is unusable.
                preconditionFailure("Unable to create an in-memory ModelContainer: \(error)")
            }
        }
    }

    /// An isolated in-memory container for tests and previews.
    static func inMemory() throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}

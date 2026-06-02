import Foundation
import SwiftData

/// Programmatic queries and writes against the SwiftData store, for contexts
/// outside SwiftUI's `@Query` (the run session save flow, preferences access,
/// tests, seeding). Main-actor bound because `ModelContext` is not `Sendable`.
@MainActor
final class PersistenceService {
    let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    /// Completed runs, newest first.
    func completedRuns() throws -> [Run] {
        let descriptor = FetchDescriptor<Run>(
            predicate: #Predicate { $0.endedAt != nil },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    /// A run still in progress (no `endedAt`), if one exists — used for crash
    /// recovery in Phase 3.
    func inProgressRun() throws -> Run? {
        var descriptor = FetchDescriptor<Run>(
            predicate: #Predicate { $0.endedAt == nil },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    /// Fetches the singleton `Preferences`, creating it on first access.
    func preferences() throws -> Preferences {
        if let existing = try modelContext.fetch(FetchDescriptor<Preferences>()).first {
            return existing
        }
        let preferences = Preferences()
        modelContext.insert(preferences)
        try save()
        return preferences
    }

    /// Deletes a run (its route points and splits cascade away).
    func delete(_ run: Run) throws {
        modelContext.delete(run)
        try save()
    }

    /// Persists pending changes if there are any.
    func save() throws {
        guard modelContext.hasChanges else { return }
        try modelContext.save()
    }
}

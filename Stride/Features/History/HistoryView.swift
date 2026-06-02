import SwiftData
import SwiftUI

/// Browse past runs. A `@Query`-backed list of completed runs with summary rows,
/// an empty state, and delete-with-confirmation.
struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(
        filter: #Predicate<Run> { $0.endedAt != nil },
        sort: \Run.startedAt,
        order: .reverse
    )
    private var runs: [Run]

    @State private var runToDelete: Run?
    @State private var insight = InsightViewModel(service: InsightServiceFactory.make())
    @Environment(PreferencesStore.self) private var preferences

    private var unit: DistanceUnit {
        preferences.distanceUnit
    }

    var body: some View {
        NavigationStack {
            Group {
                if runs.isEmpty {
                    emptyState
                } else {
                    runList
                }
            }
            .navigationTitle("History")
            .task(id: runs.count) { await insight.load(runs: runs, unit: unit) }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Runs Yet", systemImage: "figure.run")
        } description: {
            Text("Your completed runs will appear here once you finish your first run.")
        }
    }

    private var runList: some View {
        List {
            if insight.state != .unavailable {
                Section {
                    InsightCard(state: insight.state)
                }
            }
            Section {
                RunChartsView(runs: runs)
                    .padding(.vertical, Spacing.sm)
            }
            Section("Runs") {
                ForEach(runs) { run in
                    NavigationLink {
                        RunDetailView(run: run)
                    } label: {
                        RunRow(run: run, unit: unit)
                    }
                }
                .onDelete { offsets in
                    if let index = offsets.first { runToDelete = runs[index] }
                }
            }
        }
        .confirmationDialog(
            "Delete this run?",
            isPresented: Binding(get: { runToDelete != nil }, set: { if !$0 { runToDelete = nil } }),
            titleVisibility: .visible,
            presenting: runToDelete
        ) { run in
            Button("Delete Run", role: .destructive) {
                modelContext.delete(run)
                try? modelContext.save()
                WidgetUpdater.refresh(modelContext: modelContext)
                runToDelete = nil
            }
            Button("Cancel", role: .cancel) { runToDelete = nil }
        } message: { _ in
            Text("This permanently removes the run and its route from Stride.")
        }
    }
}

#Preview {
    let container = try? StrideModelContainer.inMemory()
    if let container {
        DemoData.seed(into: container.mainContext)
        return AnyView(HistoryView().modelContainer(container))
    }
    return AnyView(HistoryView())
}

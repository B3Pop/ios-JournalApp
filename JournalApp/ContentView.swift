import SwiftUI
import SwiftData
import Playgrounds

struct ContentView: View {
    // Fetches all entries, newest first. Updates automatically as data changes.
    @Query(sort: \JournalEntry.dateCreated, order: .reverse)
    private var entries: [JournalEntry]

    @State private var isShowingNewEntry = false

    var body: some View {
        NavigationStack {
            List(entries) { entry in
                NavigationLink(value: entry) {
                    JournalEntryRow(entry: entry)
                }
            }
            .navigationDestination(for: JournalEntry.self) { entry in
                EntryDetailView(entry: entry)
            }
            .overlay {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "No Entries",
                        systemImage: "book.closed",
                        description: Text("Your journal entries will appear here.")
                    )
                }
            }
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("New Entry", systemImage: "plus") {
                        isShowingNewEntry = true
                    }
                }
            }
            .sheet(isPresented: $isShowingNewEntry) {
                NewEntryView()
            }
        }
    }
}

/// A single row showing an entry's title, date, and mood.
struct JournalEntryRow: View {
    let entry: JournalEntry

    var body: some View {
        HStack(spacing: 12) {
            Text(entry.mood.emoji)
                .font(.title2)
                .accessibilityLabel(entry.mood.displayName)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.title)
                    .font(.headline)
                    .lineLimit(1)
                Text(entry.dateCreated, format: .dateTime.month().day().year().hour().minute())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: JournalEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let samples: [JournalEntry] = [
        JournalEntry(title: "Morning run", body: "Felt strong today.", mood: .great),
        JournalEntry(title: "Busy workday", body: "Lots of meetings.", mood: .okay,
                     dateCreated: .now.addingTimeInterval(-86_400)),
        JournalEntry(title: "Rainy weekend", body: "Stayed in all day.", mood: .bad,
                     dateCreated: .now.addingTimeInterval(-3 * 86_400))
    ]
    samples.forEach { container.mainContext.insert($0) }

    return ContentView()
        .modelContainer(container)
}

#Playground {
    _ = 1 + 2
}

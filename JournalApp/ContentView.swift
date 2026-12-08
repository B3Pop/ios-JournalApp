import SwiftUI
import SwiftData
import Playgrounds

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    // Fetches all entries, newest first. Inserts and deletions animate automatically.
    @Query(sort: \JournalEntry.dateCreated, order: .reverse, animation: .snappy)
    private var entries: [JournalEntry]

    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system

    @State private var isShowingNewEntry = false
    @Namespace private var transitionNamespace

    /// Entries grouped into month sections, preserving newest-first order.
    private var monthSections: [(month: Date, entries: [JournalEntry])] {
        let calendar = Calendar.current
        var sections: [(month: Date, entries: [JournalEntry])] = []
        for entry in entries {
            let month = calendar.dateInterval(of: .month, for: entry.dateCreated)?.start ?? entry.dateCreated
            if sections.last?.month == month {
                sections[sections.count - 1].entries.append(entry)
            } else {
                sections.append((month, [entry]))
            }
        }
        return sections
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(monthSections, id: \.month) { section in
                    Section {
                        ForEach(section.entries) { entry in
                            NavigationLink(value: entry) {
                                JournalEntryRow(entry: entry)
                            }
                            .matchedTransitionSource(id: entry.persistentModelID, in: transitionNamespace)
                            .swipeActions(edge: .trailing) {
                                Button("Delete", systemImage: "trash", role: .destructive) {
                                    modelContext.delete(entry)
                                }
                            }
                        }
                    } header: {
                        Text(section.month, format: .dateTime.month(.wide).year())
                    }
                }
            }
            .listStyle(.plain)
            .overlay {
                if entries.isEmpty {
                    ContentUnavailableView {
                        Label("No Entries Yet", systemImage: "book.closed")
                    } description: {
                        Text("Capture your thoughts, ideas, and how you're feeling.")
                    } actions: {
                        Button("Write First Entry") {
                            isShowingNewEntry = true
                        }
                        .buttonStyle(.glassProminent)
                    }
                    .transition(.opacity)
                }
            }
            .animation(.snappy, value: entries.isEmpty)
            .navigationTitle("Journal")
            .navigationDestination(for: JournalEntry.self) { entry in
                EntryDetailView(entry: entry)
                    .navigationTransition(.zoom(sourceID: entry.persistentModelID, in: transitionNamespace))
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Picker("Appearance", selection: $appearance) {
                            ForEach(AppAppearance.allCases) { option in
                                Label(option.title, systemImage: option.systemImage)
                                    .tag(option)
                            }
                        }
                    } label: {
                        Label("Appearance", systemImage: appearance.systemImage)
                    }
                }

                if !entries.isEmpty {
                    ToolbarItem(placement: .status) {
                        Text("^[\(entries.count) Entry](inflect: true)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                ToolbarSpacer(.flexible, placement: .bottomBar)

                ToolbarItem(placement: .bottomBar) {
                    Button("New Entry", systemImage: "square.and.pencil") {
                        isShowingNewEntry = true
                    }
                    .buttonStyle(.glassProminent)
                }
            }
            .sheet(isPresented: $isShowingNewEntry) {
                NewEntryView()
            }
        }
        // Applies the brand color to buttons, links, and controls throughout the app.
        .tint(.brand)
    }
}

/// A single row showing an entry's mood, title, a preview of its text, and its date.
struct JournalEntryRow: View {
    let entry: JournalEntry

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(entry.mood.emoji)
                .font(.title3)
                .frame(width: 40, height: 40)
                .background(entry.mood.tint.opacity(0.18), in: .circle)
                .accessibilityLabel("Mood: \(entry.mood.displayName)")

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title)
                    .font(.headline)
                    .lineLimit(1)

                if !entry.body.isEmpty {
                    Text(entry.body)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Text(entry.dateCreated, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: JournalEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let samples: [JournalEntry] = [
        JournalEntry(title: "Morning run", body: "Felt strong today. Made it around the lake twice without stopping.", mood: .great),
        JournalEntry(title: "Busy workday", body: "Lots of meetings, but shipped the new feature.", mood: .okay,
                     dateCreated: .now.addingTimeInterval(-86_400)),
        JournalEntry(title: "Rainy weekend", body: "Stayed in all day with a book.", mood: .bad,
                     dateCreated: .now.addingTimeInterval(-40 * 86_400))
    ]
    samples.forEach { container.mainContext.insert($0) }

    return ContentView()
        .modelContainer(container)
}

#Playground {
    _ = 1 + 2
}

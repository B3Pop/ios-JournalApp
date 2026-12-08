import SwiftUI
import SwiftData

/// Shows the full contents of a journal entry, with options to edit or delete it.
struct EntryDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let entry: JournalEntry

    @State private var isEditing = false
    @State private var isConfirmingDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 10) {
                    MoodBadge(mood: entry.mood)
                    Text(entry.dateCreated, format: .dateTime.weekday(.wide).month().day().year().hour().minute())
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Text(entry.title)
                    .font(.title.bold())
                    .fixedSize(horizontal: false, vertical: true)

                Divider()

                if entry.body.isEmpty {
                    Text("No text")
                        .foregroundStyle(.tertiary)
                        .italic()
                } else {
                    Text(entry.body)
                        .font(.body)
                        .lineSpacing(5)
                        .textSelection(.enabled)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            // Keeps lines a comfortable reading length on iPad.
            .frame(maxWidth: 700, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") {
                    isEditing = true
                }
            }
            ToolbarItem(placement: .bottomBar) {
                Button("Delete", systemImage: "trash", role: .destructive) {
                    isConfirmingDelete = true
                }
                .confirmationDialog(
                    "Delete this entry?",
                    isPresented: $isConfirmingDelete,
                    titleVisibility: .visible
                ) {
                    Button("Delete Entry", role: .destructive, action: delete)
                } message: {
                    Text("This can't be undone.")
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            NewEntryView(entry: entry)
        }
    }

    private func delete() {
        modelContext.delete(entry)
        dismiss()
    }
}

#Preview {
    let container = try! ModelContainer(
        for: JournalEntry.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let entry = JournalEntry(
        title: "Morning run",
        body: "Felt strong today. Made it around the lake twice without stopping.",
        mood: .great
    )
    container.mainContext.insert(entry)

    return NavigationStack {
        EntryDetailView(entry: entry)
    }
    .modelContainer(container)
}

import SwiftUI
import SwiftData

/// A screen for composing a new journal entry, or editing an existing one
/// when `entry` is provided.
struct NewEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    /// The entry being edited, or `nil` when creating a new one.
    private let entry: JournalEntry?

    @State private var title: String
    @State private var entryBody: String
    @State private var mood: Mood
    @State private var dateCreated: Date

    init(entry: JournalEntry? = nil) {
        self.entry = entry
        // Pre-fill the form from the existing entry when editing.
        _title = State(initialValue: entry?.title ?? "")
        _entryBody = State(initialValue: entry?.body ?? "")
        _mood = State(initialValue: entry?.mood ?? .okay)
        _dateCreated = State(initialValue: entry?.dateCreated ?? .now)
    }

    private var isEditing: Bool { entry != nil }

    /// An entry needs a non-blank title before it can be saved.
    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("What's on your mind?", text: $title)
                }

                Section("Mood") {
                    MoodPicker(selection: $mood)
                }

                if isEditing {
                    Section("Date") {
                        DatePicker("Date", selection: $dateCreated)
                    }
                }

                Section("Entry") {
                    TextEditor(text: $entryBody)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle(isEditing ? "Edit Entry" : "New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!canSave)
                }
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if let entry {
            entry.title = trimmedTitle
            entry.body = entryBody
            entry.mood = mood
            entry.dateCreated = dateCreated
        } else {
            let newEntry = JournalEntry(
                title: trimmedTitle,
                body: entryBody,
                mood: mood
            )
            modelContext.insert(newEntry)
        }
        dismiss()
    }
}

/// A horizontal row of emoji buttons for choosing a mood.
struct MoodPicker: View {
    @Binding var selection: Mood

    var body: some View {
        HStack {
            ForEach(Mood.allCases) { mood in
                Button {
                    selection = mood
                } label: {
                    Text(mood.emoji)
                        .font(.largeTitle)
                        .padding(6)
                        .background(
                            Circle()
                                .fill(selection == mood ? Color.accentColor.opacity(0.25) : .clear)
                        )
                        .scaleEffect(selection == mood ? 1.1 : 1.0)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel(mood.displayName)
                .accessibilityAddTraits(selection == mood ? .isSelected : [])
            }
        }
        .animation(.snappy, value: selection)
    }
}

#Preview {
    NewEntryView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}

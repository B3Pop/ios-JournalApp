import SwiftUI
import SwiftData

/// A screen for composing and saving a new journal entry.
struct NewEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var entryBody = ""
    @State private var mood: Mood = .okay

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

                Section("Entry") {
                    TextEditor(text: $entryBody)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle("New Entry")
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
        let entry = JournalEntry(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            body: entryBody,
            mood: mood
        )
        modelContext.insert(entry)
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

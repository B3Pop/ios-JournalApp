import SwiftUI
import SwiftData

/// A screen for composing a new journal entry, or editing an existing one
/// when `entry` is provided. Laid out like a document page rather than a form.
struct NewEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    /// The entry being edited, or `nil` when creating a new one.
    private let entry: JournalEntry?

    @State private var title: String
    @State private var entryBody: String
    @State private var mood: Mood
    @State private var dateCreated: Date

    private enum Field: Hashable {
        case title, body
    }

    @FocusState private var focusedField: Field?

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
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("How are you feeling?")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                        MoodPicker(selection: $mood)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        TextField("Title", text: $title, axis: .vertical)
                            .font(.title.bold())
                            .focused($focusedField, equals: .title)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .body }

                        if isEditing {
                            DatePicker("Date", selection: $dateCreated)
                                .labelsHidden()
                                .fixedSize()
                        } else {
                            Text(dateCreated, format: .dateTime.weekday(.wide).month().day().hour().minute())
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Divider()

                    TextField("Start writing…", text: $entryBody, axis: .vertical)
                        .font(.body)
                        .lineSpacing(4)
                        .lineLimit(12...)
                        .focused($focusedField, equals: .body)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: 700, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(isEditing ? "Edit Entry" : "New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm, action: save)
                        .disabled(!canSave)
                }
            }
            .onAppear {
                // Jump straight into typing for new entries.
                if !isEditing {
                    focusedField = .title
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
        HStack(spacing: 8) {
            ForEach(Mood.allCases) { mood in
                let isSelected = selection == mood
                Button {
                    selection = mood
                } label: {
                    VStack(spacing: 4) {
                        Text(mood.emoji)
                            .font(.title)
                            .scaleEffect(isSelected ? 1.15 : 1.0)
                        Text(mood.displayName)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(isSelected ? .primary : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(isSelected ? mood.tint.opacity(0.22) : Color.secondary.opacity(0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(isSelected ? mood.tint : .clear, lineWidth: 1.5)
                    )
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(mood.displayName)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}

#Preview {
    NewEntryView()
        .tint(.brand)
        .modelContainer(for: JournalEntry.self, inMemory: true)
}

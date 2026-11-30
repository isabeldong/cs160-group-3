import SwiftUI

/// The shared recipient record. What the coordinator confirms here is exactly
/// what every volunteer on the route sees at the stop.
struct RecipientRecordView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL
    var recipientID: UUID

    @State private var editor: EditorTarget?
    @State private var editingDetails = false

    struct EditorTarget: Identifiable {
        var kind: InstructionKind?
        var id: String { kind?.rawValue ?? "voice" }
    }

    var body: some View {
        if let r = store.recipient(recipientID) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header(r)

                    Button {
                        editor = EditorTarget(kind: nil)
                    } label: {
                        Label("Record an update", systemImage: "waveform.badge.mic")
                    }
                    .buttonStyle(.bigPrimary)

                    ForEach(InstructionKind.allCases) { kind in
                        InstructionAdminCard(recipient: r, kind: kind,
                                             coordinatorName: store.currentUser?.name ?? "Coordinator") {
                            editor = EditorTarget(kind: kind)
                        }
                    }

                    Card {
                        HStack {
                            Text("Needs & preferences").font(.headline)
                            Spacer()
                            Button("Edit") { editingDetails = true }
                        }
                        if r.dietaryNotes.isEmpty && r.accessibilityNotes.isEmpty {
                            Text("None recorded").foregroundStyle(.secondary)
                        }
                        if !r.dietaryNotes.isEmpty {
                            TagList(items: r.dietaryNotes, icon: "fork.knife", color: Theme.pending)
                        }
                        if !r.accessibilityNotes.isEmpty {
                            TagList(items: r.accessibilityNotes, icon: "figure.roll", color: Theme.pending)
                        }
                    }

                    let reports = store.reports(forRecipient: r.id).prefix(5)
                    if !reports.isEmpty {
                        Card {
                            Text("Recent deliveries").font(.headline)
                            ForEach(Array(reports)) { report in
                                HStack(spacing: 10) {
                                    Image(systemName: report.outcome.icon).foregroundStyle(report.outcome.color).frame(width: 24)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(report.outcome.title).font(.subheadline.weight(.medium))
                                        Text("\(report.timestamp.dayTitle) at \(report.timestamp.time) · \(store.person(report.volunteerID)?.shortName ?? "")")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }

                    NoteHistory(recipient: r)
                }
                .padding(16)
            }
            .background(Theme.background)
            .navigationTitle(r.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $editor) { target in
                InstructionEditorView(recipientID: r.id, initialKind: target.kind)
            }
            .sheet(isPresented: $editingDetails) { NeedsEditor(recipient: r) }
        }
    }

    private func header(_ r: Recipient) -> some View {
        Card(padding: 18) {
            Text(r.displayName).font(.title.bold())
            Text(r.fullAddress).foregroundStyle(.secondary)
            FlowLayout(spacing: 8) {
                Pill(text: "\(r.mealType.rawValue) × \(r.mealCount)", icon: "bag.fill", color: Theme.accent)
                ForEach(store.routes(containing: r.id)) { Pill(text: $0.title, color: .secondary) }
            }
            Divider()
            LabeledContent("Phone", value: r.phone)
            LabeledContent("Emergency contact", value: r.emergencyContact)
            HStack(spacing: 10) {
                QuickAction(title: "Call", icon: "phone.fill") {
                    if let url = Links.phone(r.phone) { openURL(url) }
                }
                QuickAction(title: "Directions", icon: "arrow.triangle.turn.up.right.diamond.fill") {
                    if let url = Links.directions(to: r) { openURL(url) }
                }
            }
        }
    }
}

private struct InstructionAdminCard: View {
    @Environment(AppStore.self) private var store
    var recipient: Recipient
    var kind: InstructionKind
    var coordinatorName: String
    var edit: () -> Void

    var body: some View {
        let state = recipient.state(kind)
        Card {
            HStack {
                Label(kind.title, systemImage: kind.icon).font(.headline)
                Spacer()
                if state.needsReview {
                    Pill(text: "Needs review", icon: "exclamationmark.triangle.fill", color: Theme.attention)
                }
                Button(isMissing(state) ? "Add" : "Edit", action: edit)
            }

            switch state {
            case .missing:
                Text(kind == .noAnswer ? "Using program guidance: \(Program.noAnswerSteps.joined(separator: " "))"
                                       : "Nothing on file.")
                    .font(.subheadline).foregroundStyle(.secondary)
            case .confirmed(let note):
                Text(note.text)
                ProvenanceLine(note: note)
                if note.confirmedBy == nil {
                    Button("Confirm as current", systemImage: "checkmark.seal") {
                        store.confirm(noteID: note.id, recipientID: recipient.id, by: coordinatorName)
                    }
                    .font(.subheadline.weight(.semibold))
                }
            case .unconfirmed(let note):
                reviewRow(note)
            case .conflict(let notes):
                Text("Volunteers see both of these until you pick one.")
                    .font(.subheadline).foregroundStyle(Theme.attention)
                ForEach(notes) { reviewRow($0) }
            }
        }
    }

    private func isMissing(_ state: InstructionState) -> Bool {
        if case .missing = state { return true }
        return false
    }

    private func reviewRow(_ note: InstructionNote) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(note.text)
            ProvenanceLine(note: note)
            HStack(spacing: 8) {
                Button {
                    withAnimation { store.confirm(noteID: note.id, recipientID: recipient.id, by: coordinatorName) }
                } label: {
                    Label("Keep this one", systemImage: "checkmark.seal.fill").font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.confirmed)
                if note.status == .pending {
                    Button("Dismiss", role: .destructive) {
                        withAnimation { store.dismiss(noteID: note.id, recipientID: recipient.id) }
                    }
                    .buttonStyle(.bordered)
                    .font(.subheadline)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.background, in: .rect(cornerRadius: 12))
    }
}

private struct NeedsEditor: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    var recipient: Recipient
    @State private var dietary = ""
    @State private var accessibility = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("One per line", text: $dietary, axis: .vertical).lineLimit(2...6)
                } header: { Text("Dietary") } footer: { Text("e.g. Low sodium, No shellfish") }
                Section {
                    TextField("One per line", text: $accessibility, axis: .vertical).lineLimit(2...6)
                } header: { Text("Accessibility") } footer: {
                    Text("Only what a volunteer needs to complete the delivery — not medical history.")
                }
            }
            .navigationTitle("Needs & preferences")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.updateDetails(recipientID: recipient.id, dietary: lines(dietary), accessibility: lines(accessibility))
                        dismiss()
                    }
                }
            }
            .onAppear {
                dietary = recipient.dietaryNotes.joined(separator: "\n")
                accessibility = recipient.accessibilityNotes.joined(separator: "\n")
            }
        }
    }

    private func lines(_ text: String) -> [String] {
        text.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }
}

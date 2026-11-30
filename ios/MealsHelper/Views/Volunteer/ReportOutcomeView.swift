import SwiftUI

struct ReportOutcomeView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var shiftID: UUID
    var recipient: Recipient
    var mode: StopDetailView.ReportMode

    @State private var outcome: DeliveryOutcome?
    @State private var note = ""
    @State private var suggestChange = false
    @State private var suggestKind: InstructionKind = .entry
    @State private var suggestText = ""

    private var options: [DeliveryOutcome] {
        mode == .delivered ? [.handedToRecipient, .leftAtDropOff, .wellnessConcern] : DeliveryOutcome.problems
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        ForEach(options) { option in
                            OutcomeTile(outcome: option, selected: outcome == option) {
                                withAnimation(.snappy) { outcome = option }
                            }
                        }
                    }

                    if let step = outcome?.nextStep {
                        Card {
                            Label("What to do next", systemImage: "arrow.forward.circle.fill")
                                .font(.headline).foregroundStyle(Theme.attention)
                            Text(step)
                            if let phone = store.coordinator?.phone, let url = Links.phone(phone) {
                                Button("Call \(store.coordinator?.firstName ?? "coordinator")", systemImage: "phone.fill") {
                                    openURL(url)
                                }
                                .buttonStyle(.bigSecondary)
                            }
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Add a note").font(.headline)
                        TextField(notePrompt, text: $note, axis: .vertical)
                            .lineLimit(3...6)
                            .padding(14)
                            .background(Theme.card, in: .rect(cornerRadius: 14))
                        Label("Tip: tap the mic on your keyboard to dictate.", systemImage: "mic.fill")
                            .font(.caption).foregroundStyle(.secondary)
                    }

                    Card {
                        Toggle(isOn: $suggestChange.animation()) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("An instruction needs updating").font(.headline)
                                Text("Your note goes to the coordinator to confirm.")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        .tint(Theme.accent)
                        if suggestChange {
                            Picker("Which instruction", selection: $suggestKind) {
                                ForEach(InstructionKind.allCases) { Text($0.title).tag($0) }
                            }
                            .pickerStyle(.menu)
                            TextField("What should it say?", text: $suggestText, axis: .vertical)
                                .lineLimit(2...4)
                                .padding(12)
                                .background(Theme.background, in: .rect(cornerRadius: 12))
                        }
                    }

                    Label("Time recorded automatically: \(Date.now.time)", systemImage: "clock.fill")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .padding(16)
            }
            .background(Theme.background)
            .navigationTitle(mode == .delivered ? "Mark delivered" : "Report a problem")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button("Save", action: save)
                    .buttonStyle(.bigPrimary)
                    .disabled(outcome == nil)
                    .padding(16)
                    .background(.bar)
            }
            .onAppear { if mode == .delivered { outcome = .handedToRecipient } }
        }
    }

    private var notePrompt: String {
        switch outcome {
        case .noAnswer: "e.g. Knocked twice and called — no answer."
        case .couldNotAccess: "e.g. Lobby door locked, buzzer didn't work."
        case .wellnessConcern: "What did you notice?"
        default: "Optional"
        }
    }

    private func save() {
        guard let outcome, let user = store.currentUser else { return }
        store.record(DeliveryReport(shiftID: shiftID, recipientID: recipient.id, volunteerID: user.id,
                                    outcome: outcome, note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                                    timestamp: .now, needsFollowUp: outcome.needsFollowUp))
        let text = suggestText.trimmingCharacters(in: .whitespacesAndNewlines)
        if suggestChange, !text.isEmpty {
            store.suggestInstruction(recipientID: recipient.id, kind: suggestKind, text: text, author: user.name)
        }
        dismiss()
    }
}

private struct OutcomeTile: View {
    var outcome: DeliveryOutcome
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: outcome.icon).font(.title2)
                Text(outcome.title).font(.subheadline.weight(.semibold)).multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
            .padding(14)
            .foregroundStyle(selected ? .white : outcome.color)
            .background(selected ? AnyShapeStyle(outcome.color) : AnyShapeStyle(Theme.card), in: .rect(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(outcome.color.opacity(selected ? 0 : 0.3)))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selected)
    }
}

struct SuggestChangeView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var recipient: Recipient
    @State private var kind: InstructionKind = .entry
    @State private var text = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Instruction", selection: $kind) {
                        ForEach(InstructionKind.allCases) { Label($0.title, systemImage: $0.icon).tag($0) }
                    }
                } footer: {
                    Text("Your note shows up next to the current instruction, marked as not confirmed, until \(store.coordinator?.firstName ?? "the coordinator") confirms it.")
                }
                Section("Current") {
                    InstructionView(recipient: recipient, kind: kind, showTitle: false)
                }
                Section("What should it say?") {
                    TextField("e.g. Use the side door — front is locked now", text: $text, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Suggest an update")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        if let user = store.currentUser {
                            store.suggestInstruction(recipientID: recipient.id, kind: kind,
                                                     text: text.trimmingCharacters(in: .whitespacesAndNewlines),
                                                     author: user.name)
                        }
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

struct ShiftFeedbackView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var shiftID: UUID
    @State private var rating: FeedbackRating?
    @State private var comment = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text("How did today's route go?").font(.title2.bold())
                HStack(spacing: 10) {
                    ForEach(FeedbackRating.allCases) { r in
                        Button { rating = r } label: {
                            VStack(spacing: 8) {
                                Image(systemName: r.icon).font(.title)
                                Text(r.title).font(.subheadline.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity, minHeight: 96)
                            .foregroundStyle(rating == r ? .white : Theme.accent)
                            .background(rating == r ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Theme.card),
                                        in: .rect(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Anything the coordinator should know?").font(.headline)
                    TextField("Optional", text: $comment, axis: .vertical)
                        .lineLimit(3...6)
                        .padding(14)
                        .background(Theme.card, in: .rect(cornerRadius: 14))
                }
                Spacer()
                Button("Finish route") {
                    store.completeShift(shiftID, feedback: rating.map {
                        ShiftFeedback(rating: $0, comment: comment, submittedAt: .now)
                    })
                    dismiss()
                }
                .buttonStyle(.bigPrimary)
            }
            .padding(20)
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Not yet") { dismiss() } }
            }
        }
        .presentationDetents([.large])
    }
}

import SwiftUI

/// Speak or type a rough update → AI drafts short instructions → the
/// coordinator edits and confirms. Nothing reaches volunteers unreviewed.
struct InstructionEditorView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var recipientID: UUID
    var initialKind: InstructionKind?

    @State private var transcriber = SpeechTranscriber()
    @State private var rawNote = ""
    @State private var drafts: [InstructionKind: String] = [:]
    @State private var aiKinds: Set<InstructionKind> = []
    @State private var isDrafting = false
    @State private var usedModel: Bool?
    @State private var didSetup = false

    var body: some View {
        NavigationStack {
            if let r = store.recipient(recipientID) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        captureSection(r)
                        if !drafts.isEmpty { draftsSection(r) }
                        addMenu
                    }
                    .padding(16)
                }
                .background(Theme.background)
                .navigationTitle(initialKind?.title ?? "Update \(r.firstName)'s record")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { transcriber.stop(); dismiss() }
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 6) {
                        Button(action: { publish(r) }) {
                            Label("Confirm & publish", systemImage: "checkmark.seal.fill")
                        }
                        .buttonStyle(.bigPrimary)
                        .disabled(publishable.isEmpty)
                        Text("Volunteers on \(store.routes(containing: r.id).map(\.name).joined(separator: ", ")) see this the next time they open the stop.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .background(.bar)
                }
                .onAppear { setup(r) }
                .onChange(of: transcriber.transcript) { _, new in rawNote = new }
            }
        }
        .interactiveDismissDisabled(!drafts.isEmpty)
    }

    // MARK: Capture

    private func captureSection(_ r: Recipient) -> some View {
        Card(padding: 18) {
            Text(initialKind == nil ? "What changed?" : "Describe the change (optional)").font(.headline)
            Text("Speak or type a rough note — e.g. “Rosa's daughter called, front door's locked now, use the side door by the mailboxes and leave it on the mat.”")
                .font(.subheadline).foregroundStyle(.secondary)

            HStack(spacing: 16) {
                Button {
                    Task { await transcriber.toggle() }
                } label: {
                    ZStack {
                        Circle()
                            .fill(transcriber.isRecording ? Theme.danger : Theme.accent)
                            .frame(width: 64, height: 64)
                        Image(systemName: transcriber.isRecording ? "stop.fill" : "mic.fill")
                            .font(.title2.weight(.semibold)).foregroundStyle(.white)
                    }
                    .overlay {
                        if transcriber.isRecording {
                            Circle().stroke(Theme.danger.opacity(0.4), lineWidth: 6)
                                .frame(width: 78, height: 78)
                                .phaseAnimator([false, true]) { view, phase in
                                    view.scaleEffect(phase ? 1.12 : 0.95).opacity(phase ? 0.2 : 0.8)
                                } animation: { _ in .easeInOut(duration: 0.8) }
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(transcriber.isRecording ? "Stop recording" : "Record a voice note")

                VStack(alignment: .leading, spacing: 2) {
                    Text(transcriber.isRecording ? "Listening…" : "Tap to speak").font(.subheadline.weight(.semibold))
                    Text("Transcribed on your device").font(.caption).foregroundStyle(.secondary)
                }
            }

            if let error = transcriber.errorMessage {
                Label(error, systemImage: "exclamationmark.circle").font(.footnote).foregroundStyle(Theme.attention)
            }

            TextField("Or type the note here", text: $rawNote, axis: .vertical)
                .lineLimit(3...8)
                .padding(12)
                .background(Theme.background, in: .rect(cornerRadius: 12))

            Button {
                Task { await runDraft(r) }
            } label: {
                if isDrafting {
                    ProgressView().tint(Theme.accent)
                } else {
                    Label("Draft instructions", systemImage: "sparkles")
                }
            }
            .buttonStyle(.bigSecondary)
            .disabled(rawNote.trimmingCharacters(in: .whitespaces).isEmpty || isDrafting)
        }
    }

    // MARK: Drafts

    private func draftsSection(_ r: Recipient) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Review before publishing").font(.title3.bold())
                Spacer()
            }
            if let usedModel {
                Label(usedModel ? "Drafted on-device with Apple Intelligence. Check every detail — codes and locations especially."
                                : "Apple Intelligence isn't available, so the note was split into sections with basic rules. Edit as needed.",
                      systemImage: usedModel ? "sparkles" : "text.badge.checkmark")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            ForEach(InstructionKind.allCases.filter { drafts[$0] != nil }) { kind in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label(kind.title, systemImage: kind.icon).font(.headline)
                        if aiKinds.contains(kind) { Pill(text: "AI draft", icon: "sparkles", color: Theme.pending) }
                        Spacer()
                        Button {
                            withAnimation { drafts[kind] = nil; aiKinds.remove(kind) }
                        } label: {
                            Image(systemName: "xmark.circle.fill").font(.title3).foregroundStyle(.tertiary)
                        }
                        .accessibilityLabel("Remove \(kind.title)")
                    }
                    if case .confirmed(let current) = r.state(kind), current.text != drafts[kind] {
                        Text("Replaces: \(current.text)").font(.caption).foregroundStyle(.secondary).strikethrough()
                    }
                    TextField(kind.title, text: binding(kind), axis: .vertical)
                        .lineLimit(2...6)
                        .padding(12)
                        .background(Theme.background, in: .rect(cornerRadius: 12))
                }
                .padding(16)
                .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
                .overlay(RoundedRectangle(cornerRadius: Theme.radius)
                    .strokeBorder(aiKinds.contains(kind) ? Theme.pending.opacity(0.4) : .clear, lineWidth: 1.5))
            }
        }
    }

    private var addMenu: some View {
        let missing = InstructionKind.allCases.filter { drafts[$0] == nil }
        return Group {
            if !missing.isEmpty {
                Menu {
                    ForEach(missing) { kind in
                        Button(kind.title, systemImage: kind.icon) {
                            withAnimation { drafts[kind] = currentText(kind) ?? "" }
                        }
                    }
                } label: {
                    Label("Write an instruction directly", systemImage: "square.and.pencil")
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
    }

    // MARK: Logic

    private var publishable: [(InstructionKind, String)] {
        InstructionKind.allCases.compactMap { kind in
            guard let text = drafts[kind]?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
            if case .confirmed(let current) = store.recipient(recipientID)?.state(kind),
               current.text == text, current.confirmedBy != nil { return nil }
            return (kind, text)
        }
    }

    private func binding(_ kind: InstructionKind) -> Binding<String> {
        Binding(get: { drafts[kind] ?? "" }, set: { drafts[kind] = $0 })
    }

    private func currentText(_ kind: InstructionKind) -> String? {
        guard let r = store.recipient(recipientID) else { return nil }
        switch r.state(kind) {
        case .confirmed(let n), .unconfirmed(let n): return n.text
        case .conflict(let notes): return notes.last?.text
        case .missing: return nil
        }
    }

    private func setup(_ r: Recipient) {
        guard !didSetup else { return }
        didSetup = true
        if let kind = initialKind { drafts[kind] = currentText(kind) ?? "" }
    }

    private func runDraft(_ r: Recipient) async {
        transcriber.stop()
        isDrafting = true
        let result = await InstructionDrafter.draft(from: rawNote, recipientName: r.firstName)
        withAnimation(.smooth) {
            for (kind, text) in result.drafts {
                drafts[kind] = text
                aiKinds.insert(kind)
            }
            usedModel = result.usedOnDeviceModel
            isDrafting = false
        }
    }

    private func publish(_ r: Recipient) {
        let name = store.currentUser?.name ?? "Coordinator"
        let original = rawNote.trimmingCharacters(in: .whitespacesAndNewlines)
        for (kind, text) in publishable {
            let fromAI = aiKinds.contains(kind)
            store.publish(recipientID: r.id, kind: kind, text: text,
                          source: fromAI ? .aiDraft : .coordinator,
                          originalText: fromAI && !original.isEmpty ? original : nil, by: name)
        }
        dismiss()
    }
}

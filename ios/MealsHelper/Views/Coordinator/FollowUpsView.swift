import SwiftUI

struct FollowUpsView: View {
    @Environment(AppStore.self) private var store
    @State private var showResolved = false

    var body: some View {
        NavigationStack {
            List {
                let review = store.recipientsNeedingReview
                if !review.isEmpty {
                    Section {
                        ForEach(review) { r in
                            NavigationLink(value: RecipientRef(id: r.id)) {
                                HStack(spacing: 12) {
                                    IconBadge(systemName: "checkmark.seal", color: Theme.attention)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(r.displayName).font(.headline)
                                        Text(reviewSummary(r)).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
                                    }
                                }
                            }
                        }
                    } header: {
                        Text("Instruction changes to confirm")
                    } footer: {
                        Text("Volunteers see conflicting notes side by side until you confirm one.")
                    }
                }

                Section {
                    Picker("Status", selection: $showResolved) {
                        Text("Open (\(store.openIssues.count))").tag(false)
                        Text("Resolved").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())

                    let issues = showResolved ? store.resolvedIssues : store.openIssues
                    if issues.isEmpty {
                        Text(showResolved ? "Nothing resolved yet." : "No open delivery problems.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(issues) { report in
                        NavigationLink(value: ReportRef(id: report.id)) { IssueRow(report: report) }
                    }
                } header: {
                    Text("Delivery problems")
                }
            }
            .navigationTitle("Follow-ups")
            .refreshable { await store.reload() }
            .coordinatorDestinations()
        }
    }

    private func reviewSummary(_ r: Recipient) -> String {
        InstructionKind.allCases.filter { r.state($0).needsReview }.map { kind in
            switch r.state(kind) {
            case .conflict(let notes): "\(kind.title): \(notes.count) notes disagree"
            default: "\(kind.title): not confirmed"
            }
        }.joined(separator: " · ")
    }
}

struct IssueRow: View {
    @Environment(AppStore.self) private var store
    var report: DeliveryReport

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadge(systemName: report.outcome.icon, color: report.outcome.color)
            VStack(alignment: .leading, spacing: 3) {
                Text("\(store.recipient(report.recipientID)?.displayName ?? "") · \(report.outcome.title)").font(.headline)
                Text("\(store.person(report.volunteerID)?.shortName ?? "") · \(report.timestamp.dayTitle) at \(report.timestamp.time)")
                    .font(.caption).foregroundStyle(.secondary)
                if !report.note.isEmpty {
                    Text(report.note).font(.subheadline).lineLimit(2)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

struct IssueDetailView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL
    var reportID: UUID

    @State private var resolution = ""
    @State private var editingInstructions = false

    var body: some View {
        if let report = store.reports.first(where: { $0.id == reportID }),
           let recipient = store.recipient(report.recipientID) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Card(padding: 18) {
                        HStack(spacing: 12) {
                            IconBadge(systemName: report.outcome.icon, color: report.outcome.color, size: 48)
                            VStack(alignment: .leading) {
                                Text(report.outcome.title).font(.title3.bold())
                                Text("\(report.timestamp.longDay) at \(report.timestamp.time)")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                        if !report.note.isEmpty {
                            Text("“\(report.note)”").font(.body).italic()
                        }
                        if let v = store.person(report.volunteerID) {
                            HStack {
                                Text("Reported by \(v.name)").font(.subheadline)
                                Spacer()
                                Button("Call", systemImage: "phone.fill") {
                                    if let url = Links.phone(v.phone) { openURL(url) }
                                }
                                .buttonStyle(.bordered).buttonBorderShape(.capsule)
                            }
                        }
                    }

                    NavigationLink(value: RecipientRef(id: recipient.id)) {
                        RecipientRow(recipient: recipient)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
                    }
                    .buttonStyle(.plain)

                    HStack(spacing: 10) {
                        QuickAction(title: "Call \(recipient.firstName)", icon: "phone.fill") {
                            if let url = Links.phone(recipient.phone) { openURL(url) }
                        }
                        QuickAction(title: "Emergency contact", icon: "person.crop.circle.badge.exclamationmark", color: Theme.attention) {
                            if let url = Links.phone(recipient.emergencyContact) { openURL(url) }
                        }
                    }

                    if let resolved = report.resolvedAt {
                        Card {
                            Label("Resolved \(resolved.stamp)", systemImage: "checkmark.circle.fill")
                                .font(.headline).foregroundStyle(Theme.confirmed)
                            if let text = report.resolution { Text(text) }
                        }
                    } else {
                        Card {
                            Text("How was it resolved?").font(.headline)
                            TextField("e.g. Reached her daughter — Bernice was at a doctor's appointment.",
                                      text: $resolution, axis: .vertical)
                                .lineLimit(2...5)
                                .padding(12)
                                .background(Theme.background, in: .rect(cornerRadius: 12))
                            Button("Mark resolved", systemImage: "checkmark") {
                                store.resolve(report.id, resolution: resolution)
                            }
                            .buttonStyle(.bigPrimary)
                            .disabled(resolution.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }

                    Button {
                        editingInstructions = true
                    } label: {
                        Label("Update \(recipient.firstName)'s instructions", systemImage: "square.and.pencil")
                    }
                    .buttonStyle(.bigSecondary)
                }
                .padding(16)
            }
            .background(Theme.background)
            .navigationTitle("Delivery problem")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $editingInstructions) {
                InstructionEditorView(recipientID: recipient.id, initialKind: nil)
            }
        }
    }
}

import SwiftUI

/// The stop screen. The action for this stop — how to get in and where the
/// meal goes — sits at the top so it can be read in a glance from the car.
struct StopDetailView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL

    var shiftID: UUID
    var recipientID: UUID

    enum ReportMode: String, Identifiable {
        case delivered, problem
        var id: String { rawValue }
    }

    @State private var reportMode: ReportMode?
    @State private var showSuggest = false

    var body: some View {
        if let recipient = store.recipient(recipientID),
           let shift = store.shift(shiftID),
           let route = store.route(shift.routeID) {
            let index = route.stopIDs.firstIndex(of: recipientID) ?? 0
            let report = store.latestReport(shiftID: shiftID, recipientID: recipientID)

            ScrollView {
                VStack(spacing: 16) {
                    header(recipient, index: index, total: route.stopIDs.count)
                    if let report { ReportStatusCard(report: report) }
                    primaryCard(recipient)
                    quickActions(recipient)
                    noAnswerCard(recipient)
                    goodToKnow(recipient)

                    Button {
                        showSuggest = true
                    } label: {
                        Label("Something's changed? Suggest an update", systemImage: "square.and.pencil")
                    }
                    .buttonStyle(.bigSecondary)

                    NoteHistory(recipient: recipient)

                    if index + 1 < route.stopIDs.count, let next = store.recipient(route.stopIDs[index + 1]) {
                        NavigationLink(value: StopRef(shiftID: shiftID, recipientID: next.id)) {
                            HStack(spacing: 12) {
                                StopNumber(number: index + 2,
                                           report: store.latestReport(shiftID: shiftID, recipientID: next.id), size: 30)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("NEXT STOP").font(.caption2.weight(.bold)).foregroundStyle(.secondary)
                                    Text("\(next.displayName) · \(next.address)").font(.subheadline.weight(.semibold))
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                            }
                            .padding(14)
                            .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(Theme.background)
            .navigationTitle("Stop \(index + 1) of \(route.stopIDs.count)")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                if report == nil || report?.outcome.isDelivered == false {
                    HStack(spacing: 12) {
                        Button { reportMode = .problem } label: {
                            Label("Problem", systemImage: "exclamationmark.triangle.fill")
                        }
                        .buttonStyle(BigButtonStyle(kind: .danger))
                        .frame(maxWidth: 150)

                        Button { reportMode = .delivered } label: {
                            Label("Delivered", systemImage: "checkmark.circle.fill")
                        }
                        .buttonStyle(.bigPrimary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
                    .background(.bar)
                }
            }
            .sheet(item: $reportMode) { mode in
                ReportOutcomeView(shiftID: shiftID, recipient: recipient, mode: mode)
            }
            .sheet(isPresented: $showSuggest) {
                SuggestChangeView(recipient: recipient)
            }
        } else {
            ContentUnavailableView("Stop not found", systemImage: "mappin.slash")
        }
    }

    // MARK: Sections

    private func header(_ r: Recipient, index: Int, total: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(r.displayName).font(.largeTitle.bold())
            Text(r.fullAddress).font(.title3).foregroundStyle(.secondary)
            FlowLayout(spacing: 8) {
                Pill(text: "\(r.mealType.rawValue) × \(r.mealCount)", icon: "bag.fill", color: Theme.accent)
                ForEach(r.dietaryNotes, id: \.self) { Pill(text: $0, icon: "fork.knife", color: Theme.pending) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func primaryCard(_ r: Recipient) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("BEFORE YOU GET OUT")
                .font(.caption.weight(.heavy))
                .foregroundStyle(Theme.accent)
            InstructionView(recipient: r, kind: .entry, large: true)
            Divider()
            InstructionView(recipient: r, kind: .dropOff, large: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
        .overlay(RoundedRectangle(cornerRadius: Theme.radius).strokeBorder(Theme.accent.opacity(0.35), lineWidth: 1.5))
    }

    private func quickActions(_ r: Recipient) -> some View {
        HStack(spacing: 10) {
            QuickAction(title: "Directions", icon: "arrow.triangle.turn.up.right.diamond.fill") {
                if let url = Links.directions(to: r) { openURL(url) }
            }
            QuickAction(title: "Call \(r.firstName)", icon: "phone.fill") {
                if let url = Links.phone(r.phone) { openURL(url) }
            }
            QuickAction(title: "Coordinator", icon: "person.badge.shield.checkmark.fill", color: Theme.attention) {
                if let phone = store.coordinator?.phone, let url = Links.phone(phone) { openURL(url) }
            }
        }
    }

    @ViewBuilder
    private func noAnswerCard(_ r: Recipient) -> some View {
        Card {
            Label(InstructionKind.noAnswer.title, systemImage: InstructionKind.noAnswer.icon)
                .font(.headline)
            switch r.state(.noAnswer) {
            case .missing:
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(Program.noAnswerSteps.enumerated()), id: \.offset) { i, step in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(i + 1)")
                                .font(.caption.bold())
                                .frame(width: 22, height: 22)
                                .background(Theme.accent.opacity(0.14), in: .circle)
                                .foregroundStyle(Theme.accent)
                            Text(step)
                        }
                    }
                }
                Text("Program guidance").font(.caption).foregroundStyle(.secondary)
            default:
                InstructionView(recipient: r, kind: .noAnswer, showTitle: false)
            }
        }
    }

    @ViewBuilder
    private func goodToKnow(_ r: Recipient) -> some View {
        let hasCommunication: Bool = { if case .missing = r.state(.communication) { return false }; return true }()
        if hasCommunication || !r.accessibilityNotes.isEmpty {
            Card {
                Label("Good to know", systemImage: "info.circle.fill").font(.headline)
                if hasCommunication {
                    InstructionView(recipient: r, kind: .communication)
                }
                if !r.accessibilityNotes.isEmpty {
                    TagList(items: r.accessibilityNotes, icon: "figure.roll", color: Theme.pending)
                }
            }
        }
    }
}

// MARK: - Supporting views

struct ReportStatusCard: View {
    var report: DeliveryReport

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadge(systemName: report.outcome.icon, color: report.outcome.color, size: 40)
            VStack(alignment: .leading, spacing: 3) {
                Text(report.outcome.title).font(.headline)
                Text("Recorded \(report.timestamp.stamp)").font(.subheadline).foregroundStyle(.secondary)
                if !report.note.isEmpty { Text(report.note).font(.subheadline) }
                if !report.outcome.isDelivered {
                    Text("This stop stays on your list to come back to.")
                        .font(.footnote).foregroundStyle(Theme.attention)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(report.outcome.color.opacity(0.1), in: .rect(cornerRadius: Theme.radius))
    }
}

struct NoteHistory: View {
    var recipient: Recipient
    @State private var expanded = false

    var body: some View {
        let past = recipient.notes.filter { $0.status == .superseded }
        if !past.isEmpty {
            DisclosureGroup(isExpanded: $expanded) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(past) { note in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(note.kind.title.uppercased()).font(.caption2.weight(.bold)).foregroundStyle(.secondary)
                            Text(note.text).strikethrough(color: .secondary).foregroundStyle(.secondary)
                            ProvenanceLine(note: note)
                        }
                    }
                }
                .padding(.top, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
            } label: {
                Label("Earlier instructions (\(past.count))", systemImage: "clock.arrow.circlepath")
                    .font(.subheadline.weight(.semibold))
            }
            .padding(16)
            .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
        }
    }
}

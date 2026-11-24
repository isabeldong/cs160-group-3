import SwiftUI

struct CoverageView: View {
    @Environment(AppStore.self) private var store
    @State private var horizon = 7
    @State private var assigning: Shift?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Range", selection: $horizon) {
                        Text("Next 7 days").tag(7)
                        Text("Next 14 days").tag(14)
                    }
                    .pickerStyle(.segmented)

                    let attention = store.shiftsNeedingAttention(days: horizon)
                    SectionTitle(title: "Needs attention", trailing: attention.isEmpty ? nil : "\(attention.count)")
                    if attention.isEmpty {
                        Card {
                            Label("Every route is covered.", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(Theme.confirmed).font(.headline)
                        }
                    }
                    ForEach(attention) { shift in
                        AttentionCard(shift: shift) { assigning = shift }
                    }

                    SectionTitle(title: "Schedule")
                    let days = Dictionary(grouping: store.upcomingShifts(days: horizon)) { $0.date }
                    ForEach(days.keys.sorted(), id: \.self) { date in
                        DayScheduleCard(date: date, shifts: store.shifts(on: date)) { assigning = $0 }
                    }
                }
                .padding(16)
            }
            .background(Theme.background)
            .navigationTitle("Coverage")
            .refreshable { await store.reload() }
            .sheet(item: $assigning) { AssignVolunteerView(shiftID: $0.id) }
            .coordinatorDestinations()
        }
    }
}

private struct AttentionCard: View {
    @Environment(AppStore.self) private var store
    var shift: Shift
    var assign: () -> Void

    var body: some View {
        Card {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(shift.date.dayTitle) · \(store.route(shift.routeID)?.title ?? "")").font(.headline)
                    CoveragePill(coverage: shift.coverage)
                }
                Spacer()
            }

            switch shift.coverage {
            case .awaitingApproval:
                if let claimant = store.person(shift.claimantID) {
                    HStack(spacing: 10) {
                        Avatar(initials: claimant.initials, size: 32, color: Theme.pending)
                        let forWhom = store.person(shift.volunteerID).map { " for \($0.shortName)" } ?? ""
                        Text("**\(claimant.shortName)** offered to cover\(forWhom)")
                    }
                    .font(.subheadline)
                    availabilityHint(claimant)
                }
                swapReason
                HStack(spacing: 10) {
                    Button("Decline") { withAnimation { store.declineClaim(shift.id) } }
                        .buttonStyle(.bigSecondary)
                    Button("Confirm") { withAnimation { store.approveClaim(shift.id) } }
                        .buttonStyle(.bigPrimary)
                }
            case .swapRequested:
                if let v = store.person(shift.volunteerID) {
                    Text("**\(v.shortName)** asked to swap out.").font(.subheadline)
                }
                swapReason
                Button("Find a replacement", systemImage: "person.badge.plus", action: assign)
                    .buttonStyle(.bigSecondary)
            case .open:
                let free = store.volunteers.filter { $0.isAvailable(on: shift.date) && !isBusy($0, shift) }
                Text(free.isEmpty ? "No one has marked this day as available."
                                  : "\(free.count) volunteer\(free.count == 1 ? "" : "s") marked available: \(free.map(\.firstName).joined(separator: ", "))")
                    .font(.subheadline).foregroundStyle(.secondary)
                Button("Assign a volunteer", systemImage: "person.badge.plus", action: assign)
                    .buttonStyle(.bigPrimary)
            case .covered:
                EmptyView()
            }
        }
    }

    @ViewBuilder
    private var swapReason: some View {
        if let swap = shift.swapRequest {
            VStack(alignment: .leading, spacing: 4) {
                Text("“\(swap.reason)”").font(.subheadline).italic()
                if let alt = swap.preferredDate {
                    Label("Could take \(alt.dayTitle) instead", systemImage: "arrow.triangle.swap")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func availabilityHint(_ person: Person) -> some View {
        let ok = person.isAvailable(on: shift.date)
        return Label(ok ? "Marked available that day" : "Not usually available that day",
                     systemImage: ok ? "checkmark.circle" : "exclamationmark.circle")
            .font(.caption).foregroundStyle(ok ? Theme.confirmed : Theme.attention)
    }

    private func isBusy(_ person: Person, _ shift: Shift) -> Bool {
        store.shifts(on: shift.date).contains { $0.volunteerID == person.id }
    }
}

private struct DayScheduleCard: View {
    @Environment(AppStore.self) private var store
    var date: Date
    var shifts: [Shift]
    var tap: (Shift) -> Void

    var body: some View {
        Card(padding: 14) {
            Text(date.dayTitle == "Today" || date.dayTitle == "Tomorrow" ? "\(date.dayTitle) · \(date.formatted(.dateTime.month().day()))" : date.longDay)
                .font(.subheadline.weight(.bold))
            ForEach(shifts) { shift in
                Button { tap(shift) } label: {
                    HStack(spacing: 10) {
                        Circle().fill(shift.coverage.color).frame(width: 10, height: 10)
                        Text(store.route(shift.routeID)?.name ?? "").font(.subheadline.weight(.semibold))
                            .frame(width: 64, alignment: .leading)
                        Text(store.person(shift.volunteerID)?.name ?? "Open")
                            .font(.subheadline)
                            .foregroundStyle(shift.volunteerID == nil ? Theme.danger : .primary)
                        Spacer()
                        if shift.coverage != .covered {
                            Image(systemName: shift.coverage.icon).foregroundStyle(shift.coverage.color)
                        }
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct AssignVolunteerView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    var shiftID: UUID

    var body: some View {
        NavigationStack {
            if let shift = store.shift(shiftID), let route = store.route(shift.routeID) {
                let weekday = shift.date.formatted(.dateTime.weekday(.wide))
                let busy = Set(store.shifts(on: shift.date).filter { $0.id != shift.id }.compactMap(\.volunteerID))
                let available = store.volunteers.filter { $0.isAvailable(on: shift.date) && !busy.contains($0.id) }
                let onOtherRoute = store.volunteers.filter { busy.contains($0.id) }
                let other = store.volunteers.filter { !$0.isAvailable(on: shift.date) && !busy.contains($0.id) }

                List {
                    Section {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(route.title).font(.headline)
                            Text("\(shift.date.longDay) · Pickup \(Program.pickupTime)").foregroundStyle(.secondary)
                        }
                    }
                    section("Available \(weekday)s", available, shift: shift)
                    section("Not marked available", other, shift: shift)
                    section("Already on another route that day", onOtherRoute, shift: shift)
                    if shift.volunteerID != nil {
                        Section {
                            Button("Remove volunteer (mark as open)", role: .destructive) {
                                store.assign(shiftID, to: nil); dismiss()
                            }
                        }
                    }
                }
                .navigationTitle("Assign volunteer")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                }
            }
        }
    }

    @ViewBuilder
    private func section(_ title: String, _ people: [Person], shift: Shift) -> some View {
        if !people.isEmpty {
            Section(title) {
                ForEach(people) { person in
                    Button {
                        store.assign(shiftID, to: person.id)
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            Avatar(initials: person.initials, size: 38)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(person.name).font(.headline)
                                let count = store.shiftCount(for: person.id, inWeekOf: shift.date)
                                Text("\(count) shift\(count == 1 ? "" : "s") this week")
                                    .font(.caption).foregroundStyle(.secondary)
                                if let dayNote = person.availabilityNote(on: shift.date) {
                                    Label(dayNote, systemImage: "clock").font(.caption).foregroundStyle(Theme.attention)
                                }
                                if !person.availabilityNote.isEmpty {
                                    Text(person.availabilityNote).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            if shift.volunteerID == person.id {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.accent)
                            } else if shift.claimantID == person.id {
                                Pill(text: "Offered", color: Theme.pending)
                            }
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

import SwiftUI

struct VolunteerShiftsView: View {
    @Environment(AppStore.self) private var store
    @State private var selected: Shift?
    @State private var pickUp: Shift?

    var body: some View {
        NavigationStack {
            Group {
                if let user = store.currentUser {
                    list(user)
                }
            }
            .navigationTitle("Shifts")
            .refreshable { await store.reload() }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        AvailabilityView()
                    } label: {
                        Label("Availability", systemImage: "calendar.badge.clock")
                    }
                }
            }
            .sheet(item: $selected) { ShiftActionSheet(shiftID: $0.id) }
            .confirmationDialog(pickUpTitle, isPresented: Binding(get: { pickUp != nil }, set: { if !$0 { pickUp = nil } }),
                                titleVisibility: .visible) {
                Button("Offer to take this shift") {
                    if let s = pickUp, let user = store.currentUser { store.claim(s.id, by: user.id) }
                    pickUp = nil
                }
            } message: {
                Text("\(store.coordinator?.firstName ?? "The coordinator") will confirm, and you'll get the same route and stop instructions.")
            }
        }
    }

    private var pickUpTitle: String {
        guard let s = pickUp, let r = store.route(s.routeID) else { return "" }
        return "Take \(r.name) on \(s.date.dayTitle)?"
    }

    @ViewBuilder
    private func list(_ user: Person) -> some View {
        let mine = store.upcomingShifts(for: user.id)
        let pending = store.pendingClaims(for: user.id)
        let open = store.openShifts(for: user.id)

        List {
            Section {
                if mine.isEmpty {
                    Text("No upcoming shifts. Pick one up below.").foregroundStyle(.secondary)
                }
                ForEach(mine) { shift in
                    Button { selected = shift } label: {
                        ShiftRow(shift: shift, showCoverage: shift.coverage != .covered)
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text("Your shifts")
            } footer: {
                Text("Can't make it? Tap a shift to request a swap — other volunteers can pick it up.")
            }

            if !pending.isEmpty {
                Section("Waiting for coordinator") {
                    ForEach(pending) { shift in
                        HStack {
                            ShiftRow(shift: shift, showCoverage: false)
                            Pill(text: "Pending", icon: "hourglass", color: Theme.pending)
                        }
                        .swipeActions {
                            Button("Withdraw", role: .destructive) { store.withdrawClaim(shift.id) }
                        }
                    }
                }
            }

            Section {
                if open.isEmpty {
                    Text("Every route is covered right now.").foregroundStyle(.secondary)
                }
                ForEach(open) { shift in
                    VStack(alignment: .leading, spacing: 10) {
                        ShiftRow(shift: shift, showCoverage: true)
                        if let swap = shift.swapRequest, let who = store.person(shift.volunteerID) {
                            Text("“\(swap.reason)” — \(who.shortName)")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        HStack {
                            if user.isAvailable(on: shift.date) {
                                Label("You're usually free \(shift.date.formatted(.dateTime.weekday(.wide)))s",
                                      systemImage: "checkmark.circle")
                                    .font(.caption).foregroundStyle(Theme.confirmed)
                            }
                            Spacer()
                            Button("Pick up") { pickUp = shift }
                                .buttonStyle(.borderedProminent)
                                .buttonBorderShape(.capsule)
                        }
                    }
                    .padding(.vertical, 4)
                }
            } header: {
                Text("Open shifts")
            }
        }
    }
}

struct ShiftRow: View {
    @Environment(AppStore.self) private var store
    var shift: Shift
    var showCoverage: Bool

    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 0) {
                Text(shift.date.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(shift.isToday ? .white : Theme.accent)
                Text(shift.date.formatted(.dateTime.day()))
                    .font(.title2.bold())
                    .foregroundStyle(shift.isToday ? .white : .primary)
            }
            .frame(width: 52, height: 52)
            .background(shift.isToday ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Theme.accent.opacity(0.1)),
                        in: .rect(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 3) {
                if let route = store.route(shift.routeID) {
                    Text(route.title).font(.headline)
                    Text("\(shift.date.dayTitle) · Pickup \(Program.pickupTime) · \(route.stopIDs.count) stops · ~\(route.estimatedMinutes) min")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                if showCoverage { CoveragePill(coverage: shift.coverage) }
            }
            Spacer(minLength: 0)
        }
        .contentShape(.rect)
    }
}

struct ShiftActionSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    var shiftID: UUID

    @State private var reason = ""
    @State private var offerAlternative = false
    @State private var alternative = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now

    var body: some View {
        NavigationStack {
            if let shift = store.shift(shiftID), let route = store.route(shift.routeID) {
                Form {
                    Section {
                        ShiftRow(shift: shift, showCoverage: true)
                    }
                    Section("Stops") {
                        ForEach(store.stops(for: route)) { stop in
                            HStack {
                                Text(stop.displayName)
                                Spacer()
                                Text(stop.address).foregroundStyle(.secondary)
                            }
                        }
                    }

                    if let swap = shift.swapRequest {
                        Section("Swap requested \(swap.requestedAt.stamp)") {
                            Text(swap.reason)
                            if let claimant = store.person(shift.claimantID) {
                                Label("\(claimant.shortName) offered to cover — waiting for \(store.coordinator?.firstName ?? "coordinator") to confirm.",
                                      systemImage: "hourglass")
                                    .foregroundStyle(Theme.pending)
                            } else {
                                Label("Posted to open shifts. You're still on this route until someone covers it.",
                                      systemImage: "info.circle")
                                    .foregroundStyle(.secondary)
                            }
                            Button("Cancel swap request", role: .destructive) {
                                store.cancelSwap(shiftID)
                                dismiss()
                            }
                        }
                    } else if !shift.isToday {
                        Section {
                            TextField("Reason (shared with the coordinator)", text: $reason, axis: .vertical)
                                .lineLimit(2...4)
                            Toggle("I could take another day instead", isOn: $offerAlternative.animation())
                            if offerAlternative {
                                DatePicker("Day", selection: $alternative, in: Date.now..., displayedComponents: .date)
                            }
                        } header: {
                            Text("Request a swap")
                        } footer: {
                            Text("Other volunteers will see this shift in Open shifts. You stay on the route until the coordinator confirms who's covering.")
                        }
                        Section {
                            Button("Request swap") {
                                store.requestSwap(shiftID, reason: reason.isEmpty ? "No reason given" : reason,
                                                  preferredDate: offerAlternative ? alternative : nil)
                                dismiss()
                            }
                            .frame(maxWidth: .infinity)
                            .fontWeight(.semibold)
                        }
                    } else {
                        Section {
                            Label("This shift is today. Please call \(store.coordinator?.firstName ?? "the coordinator") if you can't make it.",
                                  systemImage: "phone.fill")
                        }
                    }
                }
                .navigationTitle("Shift")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct AvailabilityView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var days: [DayAvailability] = []
    @State private var note = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Your coordinator uses this to assign routes. Deliveries run \(Program.deliveryWindow).")
                    .foregroundStyle(.secondary)
                AvailabilityEditor(days: $days, note: $note)
            }
            .padding(16)
        }
        .background(Theme.background)
        .navigationTitle("Availability")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    if let user = store.currentUser {
                        store.updateAvailability(for: user.id, days: days, note: note)
                    }
                    dismiss()
                }
            }
        }
        .onAppear {
            guard days.isEmpty, let user = store.currentUser else { return }
            days = user.availability.sorted { $0.displayOrder < $1.displayOrder }
            note = user.availabilityNote
        }
    }
}

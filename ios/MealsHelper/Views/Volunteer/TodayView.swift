import SwiftUI

struct TodayView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL

    enum Mode: String, CaseIterable { case list = "List", map = "Map" }
    @State private var mode: Mode = .list
    @State private var showFeedback = false
    @State private var path: [StopRef] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 16) {
                    if let user = store.currentUser,
                       let shift = store.todayShift(for: user.id),
                       let route = store.route(shift.routeID) {
                        content(shift: shift, route: route)
                    } else {
                        NoShiftToday()
                    }
                }
                .padding(16)
            }
            .background(Theme.background)
            .navigationTitle("Today")
            .refreshable { await store.reload() }
            .navigationDestination(for: StopRef.self) { ref in
                StopDetailView(shiftID: ref.shiftID, recipientID: ref.recipientID)
            }
            #if DEBUG
            .onAppear {
                // Launch with `-demoStop N` to open stop N of today's route (for screenshots).
                let n = UserDefaults.standard.integer(forKey: "demoStop")
                if n > 0, path.isEmpty, let user = store.currentUser, let shift = store.todayShift(for: user.id),
                   let route = store.route(shift.routeID), n <= route.stopIDs.count {
                    path = [StopRef(shiftID: shift.id, recipientID: route.stopIDs[n - 1])]
                }
            }
            #endif
            .toolbar {
                if let coordinator = store.coordinator, let url = Links.phone(coordinator.phone) {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Call coordinator", systemImage: "phone.fill") { openURL(url) }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func content(shift: Shift, route: Route) -> some View {
        let stops = store.stops(for: route)
        let attempted = store.attemptedCount(shiftID: shift.id)

        ShiftHeaderCard(shift: shift, route: route,
                        delivered: store.deliveredCount(shiftID: shift.id), total: stops.count)

        if shift.checkedInAt == nil {
            CheckInCard(coordinatorName: store.coordinator?.firstName ?? "your coordinator") {
                withAnimation(.smooth) { store.checkIn(shift.id) }
            }
        }

        Picker("View", selection: $mode) {
            ForEach(Mode.allCases, id: \.self) { Text($0.rawValue) }
        }
        .pickerStyle(.segmented)

        switch mode {
        case .list:
            VStack(spacing: 10) {
                ForEach(Array(stops.enumerated()), id: \.element.id) { index, stop in
                    NavigationLink(value: StopRef(shiftID: shift.id, recipientID: stop.id)) {
                        StopRow(number: index + 1, recipient: stop,
                                report: store.latestReport(shiftID: shift.id, recipientID: stop.id),
                                isNext: nextStopID(shift: shift, stops: stops) == stop.id)
                    }
                    .buttonStyle(.plain)
                }
            }
        case .map:
            RouteMapView(stops: stops, shiftID: shift.id)
                .frame(height: 480)
                .clipShape(.rect(cornerRadius: Theme.radius))
        }

        let revisit = stops.filter { store.latestReport(shiftID: shift.id, recipientID: $0.id)?.outcome.isDelivered == false }
        if !revisit.isEmpty {
            Card {
                Label("Come back to", systemImage: "arrow.uturn.backward.circle.fill")
                    .font(.headline).foregroundStyle(Theme.attention)
                ForEach(revisit) { stop in
                    NavigationLink(value: StopRef(shiftID: shift.id, recipientID: stop.id)) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(stop.displayName).font(.body.weight(.semibold))
                                Text(store.latestReport(shiftID: shift.id, recipientID: stop.id)?.outcome.title ?? "")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }

        if shift.completedAt != nil {
            Card {
                Label("Route finished — thank you!", systemImage: "heart.fill")
                    .font(.headline).foregroundStyle(Theme.confirmed)
                Text("Your notes went to \(store.coordinator?.firstName ?? "the coordinator").")
                    .foregroundStyle(.secondary)
            }
        } else if attempted == stops.count {
            Button {
                showFeedback = true
            } label: {
                Label("Finish route", systemImage: "flag.checkered")
            }
            .buttonStyle(.bigPrimary)
            .sheet(isPresented: $showFeedback) { ShiftFeedbackView(shiftID: shift.id) }
        }
    }

    private func nextStopID(shift: Shift, stops: [Recipient]) -> UUID? {
        stops.first { store.latestReport(shiftID: shift.id, recipientID: $0.id) == nil }?.id
    }
}

// MARK: - Pieces

private struct ShiftHeaderCard: View {
    var shift: Shift
    var route: Route
    var delivered: Int
    var total: Int

    var body: some View {
        Card(padding: 18) {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(shift.date.longDay.uppercased())
                        .font(.caption.weight(.bold)).foregroundStyle(.secondary)
                    Text(route.title).font(.title2.bold())
                    HStack(spacing: 12) {
                        Label(Program.pickupTime, systemImage: "clock.fill")
                        Label("\(total) stops", systemImage: "mappin.and.ellipse")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                Spacer()
                ZStack {
                    ProgressRing(progress: total == 0 ? 0 : Double(delivered) / Double(total))
                    VStack(spacing: 0) {
                        Text("\(delivered)").font(.title3.bold())
                        Text("of \(total)").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 64, height: 64)
            }
            if let checkedIn = shift.checkedInAt {
                Label("Checked in at \(checkedIn.time) · Deliver \(Program.deliveryWindow)", systemImage: "checkmark.circle.fill")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.confirmed)
            }
        }
    }
}

private struct CheckInCard: View {
    var coordinatorName: String
    var action: () -> Void

    var body: some View {
        Card(padding: 18) {
            HStack(alignment: .top, spacing: 14) {
                IconBadge(systemName: "person.2.fill", color: Theme.attention, size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Check in at pickup").font(.headline)
                    Text("Walk through today's route with \(coordinatorName) at the \(Program.pickupSite). Ask about any stop that's unclear before you head out.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
            }
            Button("I've checked in", systemImage: "checkmark", action: action)
                .buttonStyle(.bigPrimary)
        }
    }
}

struct StopRow: View {
    var number: Int
    var recipient: Recipient
    var report: DeliveryReport?
    var isNext: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            StopNumber(number: number, report: report)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(recipient.displayName).font(.headline)
                    if isNext { Pill(text: "Next", color: Theme.accent) }
                    Spacer()
                }
                Text(recipient.fullAddress).font(.subheadline).foregroundStyle(.secondary)
                if let report {
                    Label("\(report.outcome.title) · \(report.timestamp.time)", systemImage: report.outcome.icon)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(report.outcome.color)
                } else if recipient.needsReview {
                    Label("Notes disagree — check before you go", systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Theme.attention)
                } else if let headline = recipient.headline {
                    Text(headline).font(.subheadline).lineLimit(2)
                }
            }
            Image(systemName: "chevron.right").foregroundStyle(.tertiary).padding(.top, 10)
        }
        .padding(14)
        .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
        .overlay(RoundedRectangle(cornerRadius: Theme.radius)
            .strokeBorder(isNext ? Theme.accent.opacity(0.5) : .clear, lineWidth: 2))
        .opacity(report?.outcome.isDelivered == true ? 0.7 : 1)
        .contentShape(.rect)
    }
}

private struct NoShiftToday: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(spacing: 16) {
            ContentUnavailableView("No route today", systemImage: "sun.max",
                                   description: Text("Enjoy your day! Your next shift is below."))
            if let user = store.currentUser,
               let next = store.upcomingShifts(for: user.id).first,
               let route = store.route(next.routeID) {
                Card {
                    Text("NEXT SHIFT").font(.caption.weight(.bold)).foregroundStyle(.secondary)
                    Text(route.title).font(.title3.bold())
                    Text("\(next.date.longDay) · Pickup \(Program.pickupTime)").foregroundStyle(.secondary)
                }
            }
        }
    }
}

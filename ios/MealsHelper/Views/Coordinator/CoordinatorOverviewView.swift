import SwiftUI

struct CoordinatorOverviewView: View {
    @Environment(AppStore.self) private var store
    @Binding var tab: CoordinatorTab

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    greeting
                    if store.routes.isEmpty { emptyState }
                    stats
                    SectionTitle(title: "Today's routes", trailing: Date.now.formatted(.dateTime.weekday(.wide).month().day()))
                    ForEach(store.shifts(on: .now)) { shift in
                        NavigationLink(value: ShiftRef(id: shift.id)) {
                            TodayRouteCard(shift: shift)
                        }
                        .buttonStyle(.plain)
                    }
                    if !store.recentFeedback.isEmpty {
                        SectionTitle(title: "Route feedback")
                        ForEach(store.recentFeedback.prefix(3)) { shift in
                            FeedbackCard(shift: shift)
                        }
                    }
                }
                .padding(16)
            }
            .background(Theme.background)
            .navigationTitle("Overview")
            .refreshable { await store.reload() }
            .coordinatorDestinations()
        }
    }

    private var emptyState: some View {
        Card(padding: 18) {
            Label("No routes yet", systemImage: "map").font(.headline)
            Text("Load the demo set — 3 routes, 12 fictional recipients and two weeks of shifts, dated from today — to try every part of the app. You can reset it later from Profile.")
                .font(.subheadline).foregroundStyle(.secondary)
            Button {
                Task { await store.loadDemoData() }
            } label: {
                if store.isWorking { ProgressView().tint(.white) } else { Label("Load demo data", systemImage: "tray.and.arrow.down.fill") }
            }
            .buttonStyle(.bigPrimary)
            .disabled(store.isWorking)
        }
    }

    private var greeting: some View {
        let hour = Calendar.current.component(.hour, from: .now)
        let part = hour < 12 ? "Good morning" : (hour < 17 ? "Good afternoon" : "Good evening")
        return VStack(alignment: .leading, spacing: 4) {
            Text("\(part), \(store.currentUser?.firstName ?? "")").font(.title2.bold())
            Text("Here's what needs you today.").foregroundStyle(.secondary)
        }
    }

    private var stats: some View {
        let today = store.shifts(on: .now)
        let checkedIn = today.filter { $0.checkedInAt != nil }.count
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            StatTile(value: "\(checkedIn)/\(today.count)", label: "Checked in today",
                     icon: "person.crop.circle.badge.checkmark", color: Theme.accent) { }
            StatTile(value: "\(store.shiftsNeedingAttention().count)", label: "Shifts need coverage",
                     icon: "calendar.badge.exclamationmark", color: Theme.danger) { tab = .coverage }
            StatTile(value: "\(store.recipientsNeedingReview.count)", label: "Changes to confirm",
                     icon: "checkmark.seal.fill", color: Theme.attention) { tab = .followUps }
            StatTile(value: "\(store.openIssues.count)", label: "Delivery problems",
                     icon: "exclamationmark.bubble.fill", color: Theme.pending) { tab = .followUps }
        }
    }
}

private struct StatTile: View {
    var value: String
    var label: String
    var icon: String
    var color: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon).font(.title3).foregroundStyle(color)
                Text(value).font(.system(.largeTitle, design: .rounded).bold())
                Text(label).font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                    .lineLimit(2, reservesSpace: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
        }
        .buttonStyle(.plain)
    }
}

struct TodayRouteCard: View {
    @Environment(AppStore.self) private var store
    var shift: Shift

    var body: some View {
        if let route = store.route(shift.routeID) {
            let delivered = store.deliveredCount(shiftID: shift.id)
            let total = route.stopIDs.count
            let issues = store.reports(for: shift.id).filter(\.isOpen).count
            let review = store.stops(for: route).filter(\.needsReview).count

            Card {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(route.title).font(.headline)
                        if let v = store.person(shift.volunteerID) {
                            HStack(spacing: 6) {
                                Avatar(initials: v.initials, size: 22)
                                Text(v.name).font(.subheadline)
                            }
                        } else {
                            Text("No volunteer assigned").font(.subheadline.weight(.semibold)).foregroundStyle(Theme.danger)
                        }
                    }
                    Spacer()
                    if shift.completedAt != nil {
                        Pill(text: "Finished", icon: "flag.checkered", color: Theme.confirmed)
                    } else if shift.checkedInAt != nil {
                        Pill(text: "Out delivering", icon: "car.fill", color: Theme.accent)
                    } else {
                        Pill(text: "Not checked in", icon: "clock", color: .secondary)
                    }
                }
                ProgressView(value: Double(delivered), total: Double(max(total, 1)))
                    .tint(Theme.confirmed)
                HStack(spacing: 14) {
                    Text("\(delivered) of \(total) delivered").font(.footnote).foregroundStyle(.secondary)
                    Spacer()
                    if issues > 0 {
                        Label("\(issues)", systemImage: "exclamationmark.bubble.fill")
                            .font(.footnote.weight(.semibold)).foregroundStyle(Theme.attention)
                    }
                    if review > 0 {
                        Label("\(review) to confirm", systemImage: "checkmark.seal")
                            .font(.footnote.weight(.semibold)).foregroundStyle(Theme.attention)
                    }
                }
            }
        }
    }
}

private struct FeedbackCard: View {
    @Environment(AppStore.self) private var store
    var shift: Shift

    var body: some View {
        if let feedback = shift.feedback {
            Card {
                HStack(spacing: 10) {
                    IconBadge(systemName: feedback.rating.icon,
                              color: feedback.rating == .smooth ? Theme.confirmed : Theme.attention, size: 34)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(store.route(shift.routeID)?.title ?? "") · \(feedback.rating.title)")
                            .font(.subheadline.weight(.semibold))
                        Text("\(store.person(shift.volunteerID)?.shortName ?? "") · \(feedback.submittedAt.stamp)")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                if !feedback.comment.isEmpty { Text(feedback.comment).font(.subheadline) }
            }
        }
    }
}

/// One route on one day, from the coordinator's side.
struct CoordinatorRouteView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL
    var shiftID: UUID
    @State private var assigning = false

    var body: some View {
        if let shift = store.shift(shiftID), let route = store.route(shift.routeID) {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(shift.date.longDay).font(.subheadline).foregroundStyle(.secondary)
                        CoveragePill(coverage: shift.coverage)
                    }
                    HStack {
                        if let v = store.person(shift.volunteerID) {
                            Avatar(initials: v.initials, size: 36)
                            VStack(alignment: .leading) {
                                Text(v.name).font(.headline)
                                if let t = shift.checkedInAt { Text("Checked in at \(t.time)").font(.caption).foregroundStyle(.secondary) }
                            }
                            Spacer()
                            Button {
                                if let url = Links.phone(v.phone) { openURL(url) }
                            } label: { Image(systemName: "phone.fill") }
                                .buttonStyle(.bordered).buttonBorderShape(.circle)
                        } else {
                            Text("No volunteer assigned").foregroundStyle(Theme.danger)
                            Spacer()
                        }
                    }
                    Button(shift.volunteerID == nil ? "Assign a volunteer" : "Change volunteer", systemImage: "person.badge.plus") {
                        assigning = true
                    }
                }

                Section("Stops in order") {
                    ForEach(Array(store.stops(for: route).enumerated()), id: \.element.id) { index, stop in
                        NavigationLink(value: RecipientRef(id: stop.id)) {
                            HStack(spacing: 12) {
                                StopNumber(number: index + 1,
                                           report: store.latestReport(shiftID: shift.id, recipientID: stop.id), size: 30)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(stop.displayName).font(.headline)
                                    Text(stop.fullAddress).font(.subheadline).foregroundStyle(.secondary)
                                    if let report = store.latestReport(shiftID: shift.id, recipientID: stop.id) {
                                        Text("\(report.outcome.title) · \(report.timestamp.time)")
                                            .font(.caption.weight(.medium)).foregroundStyle(report.outcome.color)
                                    }
                                }
                                Spacer()
                                if stop.needsReview {
                                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(Theme.attention)
                                }
                            }
                        }
                    }
                }

                if let feedback = shift.feedback {
                    Section("Volunteer feedback") {
                        Label(feedback.rating.title, systemImage: feedback.rating.icon)
                        if !feedback.comment.isEmpty { Text(feedback.comment) }
                    }
                }
            }
            .navigationTitle(route.title)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $assigning) { AssignVolunteerView(shiftID: shiftID) }
        }
    }
}

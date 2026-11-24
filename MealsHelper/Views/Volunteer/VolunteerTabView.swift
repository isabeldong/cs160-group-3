import SwiftUI

struct StopRef: Hashable {
    let shiftID: UUID
    let recipientID: UUID
}

struct VolunteerTabView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        let openCount = store.currentUser.map { store.openShifts(for: $0.id).count } ?? 0
        TabView {
            Tab("Today", systemImage: "sun.max.fill") { TodayView() }
            Tab("Shifts", systemImage: "calendar") { VolunteerShiftsView() }
                .badge(openCount)
            Tab("Profile", systemImage: "person.crop.circle.fill") { ProfileView() }
        }
    }
}

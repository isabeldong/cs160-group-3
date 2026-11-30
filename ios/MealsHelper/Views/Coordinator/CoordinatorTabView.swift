import SwiftUI

struct ShiftRef: Hashable { let id: UUID }
struct RecipientRef: Hashable { let id: UUID }
struct ReportRef: Hashable { let id: UUID }

enum CoordinatorTab: Hashable { case overview, coverage, recipients, followUps, profile }

struct CoordinatorTabView: View {
    @Environment(AppStore.self) private var store
    @State private var tab: CoordinatorTab = .overview

    var body: some View {
        TabView(selection: $tab) {
            Tab("Overview", systemImage: "square.grid.2x2.fill", value: .overview) {
                CoordinatorOverviewView(tab: $tab)
            }
            Tab("Coverage", systemImage: "calendar", value: .coverage) {
                CoverageView()
            }
            .badge(store.shiftsNeedingAttention().count)
            Tab("Recipients", systemImage: "person.2.fill", value: .recipients) {
                RecipientsListView()
            }
            Tab("Follow-ups", systemImage: "exclamationmark.bubble.fill", value: .followUps) {
                FollowUpsView()
            }
            .badge(store.openIssues.count + store.recipientsNeedingReview.count)
            Tab("Profile", systemImage: "person.crop.circle.fill", value: .profile) {
                ProfileView()
            }
        }
    }
}

/// Registers the coordinator's shared drill-down destinations on a NavigationStack.
struct CoordinatorDestinations: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationDestination(for: ShiftRef.self) { CoordinatorRouteView(shiftID: $0.id) }
            .navigationDestination(for: RecipientRef.self) { RecipientRecordView(recipientID: $0.id) }
            .navigationDestination(for: ReportRef.self) { IssueDetailView(reportID: $0.id) }
    }
}

extension View {
    func coordinatorDestinations() -> some View { modifier(CoordinatorDestinations()) }
}

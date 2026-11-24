import SwiftUI

@main
struct MealsHelperApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
        }
    }
}

struct RootView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        Group {
            if let user = store.currentUser {
                switch user.role {
                case .volunteer: VolunteerTabView()
                case .coordinator: CoordinatorTabView()
                }
            } else {
                WelcomeView()
            }
        }
        .animation(.smooth, value: store.currentUserID)
    }
}

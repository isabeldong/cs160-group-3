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
            switch store.phase {
            case .starting, .loading:
                LoadingView()
            case .signedOut:
                WelcomeView()
            case .ready:
                if let user = store.currentUser {
                    switch user.role {
                    case .volunteer: VolunteerTabView()
                    case .coordinator: CoordinatorTabView()
                    }
                } else {
                    MissingProfileView()
                }
            }
        }
        .animation(.smooth, value: store.phase)
        .overlay(alignment: .top) { ErrorBanner() }
        .task { await store.start() }
    }
}

private struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "takeoutbag.and.cup.and.straw.fill")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Theme.accent)
            ProgressView()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }
}

private struct MissingProfileView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        VStack(spacing: 16) {
            ContentUnavailableView("Couldn't load your profile", systemImage: "person.crop.circle.badge.exclamationmark",
                                   description: Text("Check your connection and try again."))
            Button("Try again") { Task { await store.reload() } }
                .buttonStyle(.bigPrimary)
            Button("Sign out") { store.signOut() }
        }
        .padding(24)
    }
}

/// Shows server errors (failed saves, lost connection) without blocking the screen.
private struct ErrorBanner: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        if let message = store.errorMessage {
            Button {
                withAnimation { store.errorMessage = nil }
            } label: {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(message).font(.subheadline.weight(.medium)).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "xmark").font(.caption.bold())
                }
                .foregroundStyle(.white)
                .padding(14)
                .background(Theme.danger.gradient, in: .rect(cornerRadius: 16))
                .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
                .padding(.horizontal, 16)
            }
            .buttonStyle(.plain)
            .transition(.move(edge: .top).combined(with: .opacity))
            .task(id: message) {
                try? await Task.sleep(for: .seconds(6))
                withAnimation { store.errorMessage = nil }
            }
        }
    }
}

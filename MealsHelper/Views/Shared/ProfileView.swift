import SwiftUI

struct ProfileView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            if let user = store.currentUser {
                List {
                    Section {
                        HStack(spacing: 16) {
                            Avatar(initials: user.initials, size: 60)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.name).font(.title3.bold())
                                Text(user.email).foregroundStyle(.secondary)
                                Pill(text: user.role.title, icon: user.role.icon, color: Theme.accent)
                            }
                        }
                        .padding(.vertical, 6)
                    }

                    if user.role == .volunteer {
                        Section("Your availability") {
                            let available = user.availability.filter(\.isAvailable).sorted { $0.displayOrder < $1.displayOrder }
                            Text(available.isEmpty ? "Not set" : available.map(\.shortName).joined(separator: ", "))
                            if !user.availabilityNote.isEmpty {
                                Text(user.availabilityNote).foregroundStyle(.secondary)
                            }
                            NavigationLink("Edit availability") { AvailabilityView() }
                        }

                        if let coordinator = store.coordinator {
                            Section("Your coordinator") {
                                HStack(spacing: 12) {
                                    Avatar(initials: coordinator.initials, size: 40, color: Theme.attention)
                                    VStack(alignment: .leading) {
                                        Text(coordinator.name).font(.headline)
                                        Text(coordinator.phone).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button {
                                        if let url = Links.phone(coordinator.phone) { openURL(url) }
                                    } label: {
                                        Image(systemName: "phone.fill")
                                            .frame(width: 44, height: 44)
                                            .background(Theme.accent.opacity(0.12), in: .circle)
                                    }
                                    .buttonStyle(.plain)
                                    .foregroundStyle(Theme.accent)
                                }
                            }
                        }
                    }

                    Section("Program guidelines") {
                        ForEach(Program.guidelines, id: \.text) { item in
                            Label {
                                Text(item.text).font(.subheadline)
                            } icon: {
                                Image(systemName: item.icon).foregroundStyle(Theme.accent)
                            }
                        }
                    }

                    Section {
                        Button("Reset demo data", systemImage: "arrow.counterclockwise") { confirmReset = true }
                        Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive) {
                            store.signOut()
                        }
                    } footer: {
                        Text("\(Program.name) · Demo build. All recipients and contact details are fictional.")
                    }
                }
                .navigationTitle("Profile")
                .confirmationDialog("Reset all demo data?", isPresented: $confirmReset, titleVisibility: .visible) {
                    Button("Reset", role: .destructive) { store.resetDemoData() }
                } message: {
                    Text("Restores the sample routes, shifts and recipients. Changes you made will be lost.")
                }
            }
        }
    }
}

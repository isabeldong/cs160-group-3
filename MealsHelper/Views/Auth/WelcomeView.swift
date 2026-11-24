import SwiftUI

struct WelcomeView: View {
    @Environment(AppStore.self) private var store
    @State private var showSignUp = false
    @State private var showSignIn = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()
                hero
                Spacer()
                actions
            }
            .padding(24)
            .background(
                LinearGradient(colors: [Theme.accent.opacity(0.18), Theme.background],
                               startPoint: .top, endPoint: .center)
                    .ignoresSafeArea()
            )
            .navigationDestination(isPresented: $showSignIn) { SignInView() }
            .fullScreenCover(isPresented: $showSignUp) { OnboardingView() }
        }
    }

    private var hero: some View {
        VStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 32).fill(Theme.accent.gradient)
                    .frame(width: 112, height: 112)
                    .shadow(color: Theme.accent.opacity(0.35), radius: 20, y: 10)
                Image(systemName: "takeoutbag.and.cup.and.straw.fill")
                    .font(.system(size: 50, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(spacing: 8) {
                Text("Meals on Wheels Helper")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                Text("Current instructions for every stop.\nCovered routes for every day.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            VStack(alignment: .leading, spacing: 14) {
                feature("key.fill", "Know how to get in before you leave the car")
                feature("checkmark.seal.fill", "See who confirmed each instruction, and when")
                feature("arrow.triangle.swap", "Swap shifts without the phone tag")
            }
            .padding(.top, 12)
        }
    }

    private func feature(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 14) {
            IconBadge(systemName: icon, size: 34)
            Text(text).font(.subheadline.weight(.medium))
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            Button("Create an account") { showSignUp = true }
                .buttonStyle(.bigPrimary)
            Button("Sign in with email") { showSignIn = true }
                .buttonStyle(.bigSecondary)

            VStack(spacing: 8) {
                Text("Explore the demo").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                HStack(spacing: 10) {
                    demoButton("Volunteer", icon: "car.fill", email: SampleData.volunteerEmail)
                    demoButton("Coordinator", icon: "list.bullet.clipboard.fill", email: SampleData.coordinatorEmail)
                }
            }
            .padding(.top, 8)
        }
    }

    private func demoButton(_ title: String, icon: String, email: String) -> some View {
        Button {
            store.signIn(email: email)
        } label: {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(.thinMaterial, in: .capsule)
        }
        .buttonStyle(.plain)
    }
}

struct SignInView: View {
    @Environment(AppStore.self) private var store
    @State private var email = ""
    @State private var error: String?
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Welcome back").font(.largeTitle.bold())
                Text("Sign in with the email you used to sign up.")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 8) {
                TextField("you@example.org", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focused)
                    .font(.title3)
                    .padding(16)
                    .background(Theme.card, in: .rect(cornerRadius: 14))
                    .onSubmit(signIn)
                if let error {
                    Label(error, systemImage: "exclamationmark.circle.fill")
                        .font(.footnote).foregroundStyle(Theme.danger)
                }
            }

            Button("Continue", action: signIn)
                .buttonStyle(.bigPrimary)
                .disabled(email.isEmpty)

            VStack(alignment: .leading, spacing: 6) {
                Text("Demo accounts").font(.footnote.weight(.semibold))
                Text("\(SampleData.volunteerEmail) · volunteer\n\(SampleData.coordinatorEmail) · coordinator")
                    .font(.footnote.monospaced())
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 8)

            Spacer()
        }
        .padding(24)
        .background(Theme.background)
        .onAppear { focused = true }
    }

    private func signIn() {
        if !store.signIn(email: email) {
            error = "We couldn't find an account for that email."
        }
    }
}

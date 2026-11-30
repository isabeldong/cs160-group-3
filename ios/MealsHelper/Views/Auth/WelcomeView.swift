import SwiftUI

struct WelcomeView: View {
    @Environment(AppStore.self) private var store
    @State private var showSignUp = false
    @State private var showSignIn = false
    @State private var signingInAs: String?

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
            Task {
                signingInAs = email
                do {
                    try await store.signIn(email: email, password: SampleData.demoPassword)
                } catch {
                    store.errorMessage = friendlyMessage(error)
                }
                signingInAs = nil
            }
        } label: {
            HStack(spacing: 8) {
                if signingInAs == email { ProgressView() } else { Image(systemName: icon) }
                Text(title)
            }
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(.thinMaterial, in: .capsule)
        }
        .buttonStyle(.plain)
        .disabled(signingInAs != nil)
    }
}

struct SignInView: View {
    @Environment(AppStore.self) private var store
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?
    @State private var isSigningIn = false
    @FocusState private var focus: Field?

    enum Field { case email, password }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Welcome back").font(.largeTitle.bold())
                Text("Sign in with the email you used to sign up.")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 10) {
                TextField("you@example.org", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focus, equals: .email)
                    .submitLabel(.next)
                    .onSubmit { focus = .password }
                    .font(.title3)
                    .padding(16)
                    .background(Theme.card, in: .rect(cornerRadius: 14))
                SecureField("Password", text: $password)
                    .textContentType(.password)
                    .focused($focus, equals: .password)
                    .submitLabel(.go)
                    .onSubmit(signIn)
                    .font(.title3)
                    .padding(16)
                    .background(Theme.card, in: .rect(cornerRadius: 14))
                if let error {
                    Label(error, systemImage: "exclamationmark.circle.fill")
                        .font(.footnote).foregroundStyle(Theme.danger)
                }
            }

            Button(action: signIn) {
                if isSigningIn { ProgressView().tint(.white) } else { Text("Sign in") }
            }
            .buttonStyle(.bigPrimary)
            .disabled(email.isEmpty || password.isEmpty || isSigningIn)

            VStack(alignment: .leading, spacing: 6) {
                Text("Demo accounts").font(.footnote.weight(.semibold))
                Text("\(SampleData.volunteerEmail) · volunteer\n\(SampleData.coordinatorEmail) · coordinator\npassword: \(SampleData.demoPassword)")
                    .font(.footnote.monospaced())
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 8)

            Spacer()
        }
        .padding(24)
        .background(Theme.background)
        .onAppear { focus = .email }
    }

    private func signIn() {
        guard !email.isEmpty, !password.isEmpty else { return }
        isSigningIn = true
        error = nil
        Task {
            do {
                try await store.signIn(email: email, password: password)
            } catch {
                self.error = friendlyMessage(error)
            }
            isSigningIn = false
        }
    }
}

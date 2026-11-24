import SwiftUI

/// Sign-up onboarding: role → details → availability (volunteers) → how it works.
struct OnboardingView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    enum Step: Int, CaseIterable { case role, details, availability, ready }

    @State private var step: Step = .role
    @State private var role: Role = .volunteer
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var days = DayAvailability.week()
    @State private var availabilityNote = ""
    @State private var password = ""
    @State private var emailError: String?
    @State private var isSubmitting = false
    @State private var confirmationSentTo: String?

    private var steps: [Step] {
        role == .volunteer ? Step.allCases : [.role, .details, .ready]
    }

    private var stepIndex: Int { steps.firstIndex(of: step) ?? 0 }

    var body: some View {
        NavigationStack {
            if let sentTo = confirmationSentTo {
                ConfirmEmailView(email: sentTo) { dismiss() }
            } else {
                form
            }
        }
    }

    private var form: some View {
            VStack(spacing: 0) {
                ProgressView(value: Double(stepIndex + 1), total: Double(steps.count))
                    .tint(Theme.accent)
                    .padding(.horizontal, 24)
                    .padding(.top, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        switch step {
                        case .role: roleStep
                        case .details: detailsStep
                        case .availability: availabilityStep
                        case .ready: readyStep
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .id(step)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .opacity))
                }

                if let emailError {
                    Label(emailError, systemImage: "exclamationmark.circle.fill")
                        .font(.footnote).foregroundStyle(Theme.danger)
                        .padding(.horizontal, 24)
                }
                Button(action: next) {
                    if isSubmitting { ProgressView().tint(.white) }
                    else { Text(step == .ready ? "Create account" : "Continue") }
                }
                    .buttonStyle(.bigPrimary)
                    .disabled(!canContinue || isSubmitting)
                    .padding(24)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if stepIndex > 0 {
                        Button("Back", systemImage: "chevron.left") {
                            withAnimation { step = steps[stepIndex - 1] }
                        }
                    } else {
                        Button("Cancel") { dismiss() }
                    }
                }
            }
    }

    // MARK: Steps

    private var roleStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            header("How will you help?", "You can be a volunteer or a coordinator.")
            ForEach(Role.allCases) { r in
                Button { role = r } label: {
                    HStack(spacing: 16) {
                        IconBadge(systemName: r.icon, color: role == r ? .white : Theme.accent, size: 48)
                            .background(role == r ? Theme.accent : .clear, in: .rect(cornerRadius: 14))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(r.title).font(.headline)
                            Text(r.pitch).font(.subheadline).foregroundStyle(.secondary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: role == r ? "checkmark.circle.fill" : "circle")
                            .font(.title2)
                            .foregroundStyle(role == r ? Theme.accent : .secondary)
                    }
                    .padding(16)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
                    .overlay(RoundedRectangle(cornerRadius: Theme.radius)
                        .strokeBorder(role == r ? Theme.accent : .clear, lineWidth: 2))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var detailsStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            header("About you", role == .volunteer
                   ? "Your coordinator uses this to reach you about your routes."
                   : "Volunteers will see this when they need to reach you.")
            field("Full name", text: $name, content: .name)
            field("Email", text: $email, content: .emailAddress, keyboard: .emailAddress)
            field("Phone", text: $phone, content: .telephoneNumber, keyboard: .phonePad)
            VStack(alignment: .leading, spacing: 6) {
                Text("Password").font(.subheadline.weight(.semibold))
                SecureField("At least 8 characters", text: $password)
                    .textContentType(.newPassword)
                    .padding(14)
                    .background(Theme.card, in: .rect(cornerRadius: 14))
            }
        }
    }

    private var availabilityStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            header("When can you deliver?", "Deliveries run \(Program.deliveryWindow), with pickup at \(Program.pickupTime). You can change this anytime.")
            AvailabilityEditor(days: $days, note: $availabilityNote)
        }
    }

    private var readyStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            header("You're all set, \(name.split(separator: " ").first.map(String.init) ?? "")",
                   "Here's how a shift works.")
            let items: [(String, String, String)] = role == .volunteer ? [
                ("person.2.fill", "Check in at pickup", "Walk through the route with your coordinator and ask about anything unclear."),
                ("key.fill", "Open each stop before you get out", "How to get in and where to leave the meal are at the top."),
                ("checkmark.seal.fill", "Trust what's confirmed", "Every instruction shows who confirmed it and when. Conflicting notes are shown side by side."),
                ("phone.fill", "Not going as planned?", "The program's next step is on every stop, with one tap to call the coordinator."),
            ] : [
                ("calendar", "Keep routes covered", "See open shifts and swap requests, and assign volunteers by availability."),
                ("checkmark.seal.fill", "Confirm changes once", "Update the shared recipient record and every volunteer on that route sees it."),
                ("waveform", "Speak an update", "Record a quick voice note — AI drafts the instruction, and you review it before it's published."),
                ("exclamationmark.bubble.fill", "Follow up on problems", "Missed deliveries and concerns land in one list."),
            ]
            ForEach(items, id: \.0) { icon, title, detail in
                HStack(alignment: .top, spacing: 14) {
                    IconBadge(systemName: icon, size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.headline)
                        Text(detail).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    // MARK: Helpers

    private func header(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.largeTitle.bold())
            Text(subtitle).foregroundStyle(.secondary)
        }
    }

    private func field(_ label: String, text: Binding<String>, content: UITextContentType,
                       keyboard: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.subheadline.weight(.semibold))
            TextField(label, text: text)
                .textContentType(content)
                .keyboardType(keyboard)
                .textInputAutocapitalization(content == .name ? .words : .never)
                .autocorrectionDisabled()
                .font(.body)
                .padding(14)
                .background(Theme.card, in: .rect(cornerRadius: 14))
        }
    }

    private var canContinue: Bool {
        switch step {
        case .details:
            !name.trimmingCharacters(in: .whitespaces).isEmpty && email.contains("@") && email.contains(".")
                && password.count >= 8
        default: true
        }
    }

    private func next() {
        emailError = nil
        if step == .ready {
            let person = Person(name: name.trimmingCharacters(in: .whitespaces),
                                email: email.trimmingCharacters(in: .whitespaces).lowercased(),
                                phone: phone, role: role,
                                availability: days, availabilityNote: availabilityNote)
            isSubmitting = true
            Task {
                do {
                    if try await store.signUp(person, password: password) {
                        withAnimation { confirmationSentTo = person.email }
                    } else {
                        dismiss() // Signed in right away; the root view switches to the app.
                    }
                } catch {
                    emailError = friendlyMessage(error)
                }
                isSubmitting = false
            }
            return
        }
        withAnimation(.smooth) { step = steps[stepIndex + 1] }
    }
}

/// Day-by-day availability with per-day notes, shared by onboarding and the Shifts tab.
struct AvailabilityEditor: View {
    @Binding var days: [DayAvailability]
    @Binding var note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 0) {
                ForEach($days) { $day in
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle(isOn: $day.isAvailable.animation()) {
                            Text(day.name).font(.body.weight(.medium))
                        }
                        .tint(Theme.accent)
                        if day.isAvailable {
                            TextField("Note (optional) — e.g. after 10:30", text: $day.note)
                                .font(.subheadline)
                                .padding(10)
                                .background(Theme.background, in: .rect(cornerRadius: 10))
                        }
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
                    if day.id != days.last?.id { Divider().padding(.leading, 16) }
                }
            }
            .background(Theme.card, in: .rect(cornerRadius: Theme.radius))

            VStack(alignment: .leading, spacing: 6) {
                Text("Changes coming up").font(.subheadline.weight(.semibold))
                TextField("e.g. Away Dec 20 – Jan 3", text: $note, axis: .vertical)
                    .lineLimit(2...4)
                    .padding(14)
                    .background(Theme.card, in: .rect(cornerRadius: 14))
            }
        }
    }
}

private struct ConfirmEmailView: View {
    var email: String
    var done: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            IconBadge(systemName: "envelope.badge.fill", size: 88)
            Text("Check your email").font(.largeTitle.bold())
            Text("We sent a confirmation link to **\(email)**. Tap it, then come back and sign in.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()
            Button("Back to sign in", action: done)
                .buttonStyle(.bigPrimary)
        }
        .padding(24)
        .background(Theme.background)
    }
}

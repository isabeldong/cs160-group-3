import Foundation
import Observation

/// The shared record. Volunteers and coordinators read the same recipients,
/// so a change the coordinator confirms reaches whoever delivers next.
@Observable
final class AppStore {
    var people: [Person] = []
    var recipients: [Recipient] = []
    var routes: [Route] = []
    var shifts: [Shift] = []
    var reports: [DeliveryReport] = []
    var currentUserID: UUID?

    private static let seedVersion = 1

    private struct Snapshot: Codable {
        var seedVersion: Int
        var people: [Person]
        var recipients: [Recipient]
        var routes: [Route]
        var shifts: [Shift]
        var reports: [DeliveryReport]
        var currentUserID: UUID?
    }

    private static var fileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("meals-helper-state.json")
    }

    init(inMemory: Bool = false) {
        if !inMemory, let data = try? Data(contentsOf: Self.fileURL),
           let snap = try? JSONDecoder().decode(Snapshot.self, from: data),
           snap.seedVersion == Self.seedVersion {
            people = snap.people
            recipients = snap.recipients
            routes = snap.routes
            shifts = snap.shifts
            reports = snap.reports
            currentUserID = snap.currentUserID
        } else {
            apply(SampleData.make())
        }
        isPersistent = !inMemory
        #if DEBUG
        // Launch with `-demoEmail someone@demo.org` to start signed in (handy for screenshots).
        if let email = UserDefaults.standard.string(forKey: "demoEmail") { signIn(email: email) }
        #endif
    }

    private var isPersistent = true

    private func apply(_ data: SampleData) {
        people = data.people
        recipients = data.recipients
        routes = data.routes
        shifts = data.shifts
        reports = data.reports
    }

    private func save() {
        guard isPersistent else { return }
        let snap = Snapshot(seedVersion: Self.seedVersion, people: people, recipients: recipients,
                            routes: routes, shifts: shifts, reports: reports, currentUserID: currentUserID)
        if let data = try? JSONEncoder().encode(snap) {
            try? data.write(to: Self.fileURL, options: .atomic)
        }
    }

    /// Restores the demo data but keeps the current user signed in if they still exist.
    func resetDemoData() {
        let email = currentUser?.email
        apply(SampleData.make())
        currentUserID = people.first { $0.email == email }?.id
        save()
    }

    // MARK: - Lookups

    var currentUser: Person? { person(currentUserID) }
    var coordinator: Person? { people.first { $0.role == .coordinator } }
    var volunteers: [Person] { people.filter { $0.role == .volunteer }.sorted { $0.name < $1.name } }

    func person(_ id: UUID?) -> Person? { id.flatMap { id in people.first { $0.id == id } } }
    func recipient(_ id: UUID) -> Recipient? { recipients.first { $0.id == id } }
    func route(_ id: UUID) -> Route? { routes.first { $0.id == id } }
    func shift(_ id: UUID) -> Shift? { shifts.first { $0.id == id } }

    func stops(for route: Route) -> [Recipient] { route.stopIDs.compactMap(recipient) }
    func routes(containing recipientID: UUID) -> [Route] { routes.filter { $0.stopIDs.contains(recipientID) } }

    private var today: Date { Calendar.current.startOfDay(for: .now) }

    // MARK: - Auth

    @discardableResult
    func signIn(email: String) -> Bool {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let person = people.first(where: { $0.email.lowercased() == normalized }) else { return false }
        currentUserID = person.id
        save()
        return true
    }

    func emailExists(_ email: String) -> Bool {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return people.contains { $0.email.lowercased() == normalized }
    }

    func signUp(_ person: Person) {
        people.append(person)
        currentUserID = person.id
        save()
    }

    func signOut() {
        currentUserID = nil
        save()
    }

    func updateProfile(_ person: Person) {
        guard let i = people.firstIndex(where: { $0.id == person.id }) else { return }
        people[i] = person
        save()
    }

    // MARK: - Shifts (volunteer)

    func shifts(for personID: UUID) -> [Shift] {
        shifts.filter { $0.volunteerID == personID }.sorted { $0.date < $1.date }
    }

    func todayShift(for personID: UUID) -> Shift? {
        shifts.first { $0.volunteerID == personID && $0.isToday }
    }

    func upcomingShifts(for personID: UUID) -> [Shift] {
        shifts(for: personID).filter { $0.date >= today }
    }

    /// Shifts another volunteer could pick up: unassigned or offered up for a swap.
    func openShifts(for personID: UUID) -> [Shift] {
        shifts
            .filter { !$0.isPast && $0.volunteerID != personID && $0.claimantID == nil }
            .filter { $0.coverage == .open || $0.coverage == .swapRequested }
            .sorted { $0.date < $1.date }
    }

    func pendingClaims(for personID: UUID) -> [Shift] {
        shifts.filter { $0.claimantID == personID && !$0.isPast }.sorted { $0.date < $1.date }
    }

    private func mutateShift(_ id: UUID, _ body: (inout Shift) -> Void) {
        guard let i = shifts.firstIndex(where: { $0.id == id }) else { return }
        body(&shifts[i])
        save()
    }

    func checkIn(_ shiftID: UUID) { mutateShift(shiftID) { $0.checkedInAt = .now } }

    func requestSwap(_ shiftID: UUID, reason: String, preferredDate: Date?) {
        mutateShift(shiftID) { $0.swapRequest = SwapRequest(reason: reason, preferredDate: preferredDate, requestedAt: .now) }
    }

    func cancelSwap(_ shiftID: UUID) {
        mutateShift(shiftID) { $0.swapRequest = nil; $0.claimantID = nil }
    }

    func claim(_ shiftID: UUID, by personID: UUID) { mutateShift(shiftID) { $0.claimantID = personID } }

    func withdrawClaim(_ shiftID: UUID) { mutateShift(shiftID) { $0.claimantID = nil } }

    func completeShift(_ shiftID: UUID, feedback: ShiftFeedback?) {
        mutateShift(shiftID) { $0.completedAt = .now; $0.feedback = feedback }
    }

    func updateAvailability(for personID: UUID, days: [DayAvailability], note: String) {
        guard let i = people.firstIndex(where: { $0.id == personID }) else { return }
        people[i].availability = days
        people[i].availabilityNote = note
        save()
    }

    // MARK: - Shifts (coordinator)

    func shifts(on date: Date) -> [Shift] {
        shifts.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
            .sorted { (route($0.routeID)?.number ?? 0) < (route($1.routeID)?.number ?? 0) }
    }

    func upcomingShifts(days: Int) -> [Shift] {
        let end = Calendar.current.date(byAdding: .day, value: days, to: today)!
        return shifts.filter { $0.date >= today && $0.date < end }.sorted { $0.date < $1.date }
    }

    func shiftsNeedingAttention(days: Int = 7) -> [Shift] {
        upcomingShifts(days: days).filter { $0.coverage.needsAttention }
    }

    func approveClaim(_ shiftID: UUID) {
        mutateShift(shiftID) { s in
            guard let claimant = s.claimantID else { return }
            s.volunteerID = claimant
            s.claimantID = nil
            s.swapRequest = nil
        }
    }

    func declineClaim(_ shiftID: UUID) { mutateShift(shiftID) { $0.claimantID = nil } }

    func assign(_ shiftID: UUID, to personID: UUID?) {
        mutateShift(shiftID) { s in
            s.volunteerID = personID
            s.claimantID = nil
            s.swapRequest = nil
        }
    }

    func shiftCount(for personID: UUID, inWeekOf date: Date) -> Int {
        guard let week = Calendar.current.dateInterval(of: .weekOfYear, for: date) else { return 0 }
        return shifts.filter { $0.volunteerID == personID && week.contains($0.date) }.count
    }

    // MARK: - Deliveries

    func reports(for shiftID: UUID) -> [DeliveryReport] {
        reports.filter { $0.shiftID == shiftID }
    }

    func latestReport(shiftID: UUID, recipientID: UUID) -> DeliveryReport? {
        reports.filter { $0.shiftID == shiftID && $0.recipientID == recipientID }.max { $0.timestamp < $1.timestamp }
    }

    func reports(forRecipient recipientID: UUID) -> [DeliveryReport] {
        reports.filter { $0.recipientID == recipientID }.sorted { $0.timestamp > $1.timestamp }
    }

    func deliveredCount(shiftID: UUID) -> Int {
        guard let shift = shift(shiftID), let route = route(shift.routeID) else { return 0 }
        return route.stopIDs.filter { latestReport(shiftID: shiftID, recipientID: $0)?.outcome.isDelivered == true }.count
    }

    func attemptedCount(shiftID: UUID) -> Int {
        guard let shift = shift(shiftID), let route = route(shift.routeID) else { return 0 }
        return route.stopIDs.filter { latestReport(shiftID: shiftID, recipientID: $0) != nil }.count
    }

    func record(_ report: DeliveryReport) {
        reports.append(report)
        save()
    }

    var openIssues: [DeliveryReport] {
        reports.filter(\.isOpen).sorted { $0.timestamp > $1.timestamp }
    }

    var resolvedIssues: [DeliveryReport] {
        reports.filter { $0.needsFollowUp && $0.resolvedAt != nil }.sorted { $0.timestamp > $1.timestamp }
    }

    func resolve(_ reportID: UUID, resolution: String) {
        guard let i = reports.firstIndex(where: { $0.id == reportID }) else { return }
        reports[i].resolvedAt = .now
        reports[i].resolution = resolution
        save()
    }

    var recentFeedback: [Shift] {
        shifts.filter { $0.feedback != nil }.sorted { ($0.feedback?.submittedAt ?? .distantPast) > ($1.feedback?.submittedAt ?? .distantPast) }
    }

    // MARK: - Instructions (shared recipient record)

    private func mutateRecipient(_ id: UUID, _ body: (inout Recipient) -> Void) {
        guard let i = recipients.firstIndex(where: { $0.id == id }) else { return }
        body(&recipients[i])
        save()
    }

    var recipientsNeedingReview: [Recipient] { recipients.filter(\.needsReview) }

    /// A volunteer reports that an instruction looks wrong. It stays pending
    /// (and visible next to the current one) until the coordinator confirms.
    func suggestInstruction(recipientID: UUID, kind: InstructionKind, text: String, author: String) {
        mutateRecipient(recipientID) {
            $0.notes.append(InstructionNote(kind: kind, text: text, status: .pending, source: .volunteer,
                                            author: author, createdAt: .now))
        }
    }

    /// Coordinator keeps one existing note; every other active note of that kind is superseded.
    func confirm(noteID: UUID, recipientID: UUID, by name: String) {
        mutateRecipient(recipientID) { r in
            guard let note = r.notes.first(where: { $0.id == noteID }) else { return }
            for i in r.notes.indices where r.notes[i].kind == note.kind && r.notes[i].status != .superseded {
                if r.notes[i].id == noteID {
                    r.notes[i].status = .confirmed
                    r.notes[i].confirmedBy = name
                    r.notes[i].confirmedAt = .now
                } else {
                    r.notes[i].status = .superseded
                }
            }
        }
    }

    /// Coordinator publishes a new confirmed instruction, replacing the current ones of that kind.
    func publish(recipientID: UUID, kind: InstructionKind, text: String, source: NoteSource,
                 originalText: String?, by name: String) {
        mutateRecipient(recipientID) { r in
            for i in r.notes.indices where r.notes[i].kind == kind && r.notes[i].status != .superseded {
                r.notes[i].status = .superseded
            }
            r.notes.append(InstructionNote(kind: kind, text: text, status: .confirmed, source: source, author: name,
                                           createdAt: .now, confirmedBy: name, confirmedAt: .now,
                                           originalText: originalText))
        }
    }

    func dismiss(noteID: UUID, recipientID: UUID) {
        mutateRecipient(recipientID) { r in
            if let i = r.notes.firstIndex(where: { $0.id == noteID }) { r.notes[i].status = .superseded }
        }
    }

    func updateDetails(recipientID: UUID, dietary: [String], accessibility: [String]) {
        mutateRecipient(recipientID) {
            $0.dietaryNotes = dietary
            $0.accessibilityNotes = accessibility
        }
    }
}

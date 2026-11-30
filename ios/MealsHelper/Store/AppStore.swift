import Foundation
import Observation
import Supabase

/// The shared record, backed by Supabase. Volunteers and coordinators read the
/// same recipients, so a change the coordinator confirms reaches whoever
/// delivers next — live, via Realtime.
///
/// Mutations update local state immediately (so the UI stays snappy with a bag
/// in one hand), then write to Supabase. If a write fails, the error is shown
/// and the data is reloaded from the server.
@MainActor
@Observable
final class AppStore {
    enum Phase { case starting, signedOut, loading, ready }

    var phase: Phase = .starting
    var people: [Person] = []
    var recipients: [Recipient] = []
    var routes: [Route] = []
    var shifts: [Shift] = []
    var reports: [DeliveryReport] = []
    var currentUserID: UUID?
    var errorMessage: String?
    var isWorking = false

    private var authUserID: UUID?
    private var started = false
    private var channel: RealtimeChannelV2?
    private var realtimeTask: Task<Void, Never>?
    private var pendingReload: Task<Void, Never>?

    // MARK: - Session lifecycle

    /// Follows the auth session for the app's lifetime. Call once from the root view.
    func start() async {
        guard !started else { return }
        started = true
        for await (event, session) in supabase.auth.authStateChanges {
            if let session, event != .signedOut {
                if authUserID != session.user.id {
                    authUserID = session.user.id
                    await enterSession()
                }
            } else if event == .initialSession || event == .signedOut {
                await leaveSession()
                #if DEBUG
                if event == .initialSession, let email = UserDefaults.standard.string(forKey: "demoEmail"), !email.isEmpty {
                    try? await signIn(email: email, password: SampleData.demoPassword)
                }
                #endif
            }
        }
    }

    private func enterSession() async {
        phase = .loading
        await reload()
        await subscribeToChanges()
        phase = .ready
    }

    private func leaveSession() async {
        realtimeTask?.cancel()
        realtimeTask = nil
        if let channel { await supabase.removeChannel(channel) }
        channel = nil
        authUserID = nil
        currentUserID = nil
        people = []; recipients = []; routes = []; shifts = []; reports = []
        phase = .signedOut
    }

    /// Fetches everything this user is allowed to see (row-level security decides what that is).
    func reload() async {
        do {
            async let profileRows: [Rows.Profile] = supabase.from("profiles").select().execute().value
            async let recipientRows: [Rows.Recipient] = supabase.from("recipients").select().execute().value
            async let noteRows: [Rows.Note] = supabase.from("instruction_notes").select().execute().value
            async let routeRows: [Rows.Route] = supabase.from("routes").select().order("number").execute().value
            async let shiftRows: [Rows.Shift] = supabase.from("shifts").select().order("date").execute().value
            async let reportRows: [Rows.Report] = supabase.from("delivery_reports").select().execute().value

            let (p, r, n, ro, s, re) = try await (profileRows, recipientRows, noteRows, routeRows, shiftRows, reportRows)

            let notesByRecipient = Dictionary(grouping: n, by: \.recipient_id)
            people = p.map(Person.init)
            recipients = r.map { row in
                Recipient(row, notes: (notesByRecipient[row.id] ?? []).compactMap(InstructionNote.init))
            }
            routes = ro.map(Route.init)
            shifts = s.map(Shift.init)
            reports = re.compactMap(DeliveryReport.init)
            currentUserID = people.first { $0.userID != nil && $0.userID == authUserID }?.id
        } catch {
            show(error)
        }
    }

    private func subscribeToChanges() async {
        guard channel == nil else { return }
        let channel = supabase.channel("meals-helper")
        let changes = channel.postgresChange(AnyAction.self, schema: "public")
        do {
            try await channel.subscribeWithError()
        } catch {
            return // Realtime is a nice-to-have; pull to refresh still works.
        }
        self.channel = channel
        realtimeTask = Task { [weak self] in
            for await _ in changes {
                self?.scheduleReload()
            }
        }
    }

    /// Coalesces bursts of change events (e.g. a demo reset) into one reload.
    private func scheduleReload() {
        pendingReload?.cancel()
        pendingReload = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            await self?.reload()
        }
    }

    private func show(_ error: Error) {
        if error is CancellationError { return }
        errorMessage = friendlyMessage(error)
    }

    /// Runs a server write in the background; on failure, shows why and resyncs.
    private func sync(_ operation: @escaping () async throws -> Void) {
        Task {
            do {
                try await operation()
            } catch {
                show(error)
                await reload()
            }
        }
    }

    // MARK: - Auth

    func signIn(email: String, password: String) async throws {
        try await supabase.auth.signIn(
            email: email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
            password: password)
    }

    /// Creates the account. Returns `true` if the user must confirm their email before signing in.
    func signUp(_ person: Person, password: String) async throws -> Bool {
        let availability: [AnyJSON] = person.availability.map {
            .object(["weekday": .integer($0.weekday), "isAvailable": .bool($0.isAvailable), "note": .string($0.note)])
        }
        let response = try await supabase.auth.signUp(
            email: person.email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
            password: password,
            data: [
                "name": .string(person.name),
                "phone": .string(person.phone),
                "role": .string(person.role.rawValue),
                "availability": .array(availability),
                "availability_note": .string(person.availabilityNote),
            ])
        return response.session == nil
    }

    func signOut() {
        Task { try? await supabase.auth.signOut() }
    }

    // MARK: - Lookups

    var currentUser: Person? { person(currentUserID) }
    var isCoordinator: Bool { currentUser?.role == .coordinator }
    var coordinator: Person? {
        people.filter { $0.role == .coordinator }.sorted { ($0.userID != nil ? 0 : 1) < ($1.userID != nil ? 0 : 1) }.first
    }
    var volunteers: [Person] { people.filter { $0.role == .volunteer }.sorted { $0.name < $1.name } }

    func person(_ id: UUID?) -> Person? { id.flatMap { id in people.first { $0.id == id } } }
    func recipient(_ id: UUID) -> Recipient? { recipients.first { $0.id == id } }
    func route(_ id: UUID) -> Route? { routes.first { $0.id == id } }
    func shift(_ id: UUID) -> Shift? { shifts.first { $0.id == id } }

    func stops(for route: Route) -> [Recipient] { route.stopIDs.compactMap(recipient) }
    func routes(containing recipientID: UUID) -> [Route] { routes.filter { $0.stopIDs.contains(recipientID) } }

    private var today: Date { Calendar.current.startOfDay(for: .now) }

    // MARK: - Profile

    func updateAvailability(for personID: UUID, days: [DayAvailability], note: String) {
        guard let i = people.firstIndex(where: { $0.id == personID }) else { return }
        people[i].availability = days
        people[i].availabilityNote = note
        sync {
            try await supabase.from("profiles")
                .update(["availability": try AnyJSON(days), "availability_note": .string(note)] as [String: AnyJSON])
                .eq("id", value: personID)
                .execute()
        }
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
    }

    func checkIn(_ shiftID: UUID) {
        mutateShift(shiftID) { $0.checkedInAt = .now }
        sync { try await supabase.rpc("check_in", params: Rows.ShiftParam(shift_id: shiftID)).execute() }
    }

    func requestSwap(_ shiftID: UUID, reason: String, preferredDate: Date?) {
        mutateShift(shiftID) { $0.swapRequest = SwapRequest(reason: reason, preferredDate: preferredDate, requestedAt: .now) }
        sync {
            try await supabase.rpc("request_swap", params: Rows.SwapParams(shift_id: shiftID, reason: reason,
                                                                            preferred_date: preferredDate)).execute()
        }
    }

    func cancelSwap(_ shiftID: UUID) {
        mutateShift(shiftID) { $0.swapRequest = nil; $0.claimantID = nil }
        sync { try await supabase.rpc("cancel_swap", params: Rows.ShiftParam(shift_id: shiftID)).execute() }
    }

    func claim(_ shiftID: UUID, by personID: UUID) {
        mutateShift(shiftID) { $0.claimantID = personID }
        sync { try await supabase.rpc("claim_shift", params: Rows.ShiftParam(shift_id: shiftID)).execute() }
    }

    func withdrawClaim(_ shiftID: UUID) {
        mutateShift(shiftID) { $0.claimantID = nil }
        sync { try await supabase.rpc("withdraw_claim", params: Rows.ShiftParam(shift_id: shiftID)).execute() }
    }

    func completeShift(_ shiftID: UUID, feedback: ShiftFeedback?) {
        mutateShift(shiftID) { $0.completedAt = .now; $0.feedback = feedback }
        sync {
            try await supabase.rpc("complete_shift", params: Rows.CompleteParams(shift_id: shiftID, feedback: feedback)).execute()
        }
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

    private func pushCoverage(_ shiftID: UUID) {
        guard let s = shift(shiftID) else { return }
        let values: [String: AnyJSON] = [
            "volunteer_id": .id(s.volunteerID),
            "claimant_id": .id(s.claimantID),
            "swap_request": s.swapRequest == nil ? .null : ((try? AnyJSON(s.swapRequest)) ?? .null),
        ]
        sync { try await supabase.from("shifts").update(values).eq("id", value: shiftID).execute() }
    }

    func approveClaim(_ shiftID: UUID) {
        mutateShift(shiftID) { s in
            guard let claimant = s.claimantID else { return }
            s.volunteerID = claimant
            s.claimantID = nil
            s.swapRequest = nil
        }
        pushCoverage(shiftID)
    }

    func declineClaim(_ shiftID: UUID) {
        mutateShift(shiftID) { $0.claimantID = nil }
        pushCoverage(shiftID)
    }

    func assign(_ shiftID: UUID, to personID: UUID?) {
        mutateShift(shiftID) { s in
            s.volunteerID = personID
            s.claimantID = nil
            s.swapRequest = nil
        }
        pushCoverage(shiftID)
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
        sync { try await supabase.from("delivery_reports").insert(report.row).execute() }
    }

    var openIssues: [DeliveryReport] {
        reports.filter(\.isOpen).sorted { $0.timestamp > $1.timestamp }
    }

    var resolvedIssues: [DeliveryReport] {
        reports.filter { $0.needsFollowUp && $0.resolvedAt != nil }.sorted { $0.timestamp > $1.timestamp }
    }

    func resolve(_ reportID: UUID, resolution: String) {
        guard let i = reports.firstIndex(where: { $0.id == reportID }) else { return }
        let now = Date.now
        reports[i].resolvedAt = now
        reports[i].resolution = resolution
        sync {
            try await supabase.from("delivery_reports")
                .update(["resolved_at": .date(now), "resolution": .string(resolution)] as [String: AnyJSON])
                .eq("id", value: reportID)
                .execute()
        }
    }

    var recentFeedback: [Shift] {
        shifts.filter { $0.feedback != nil }
            .sorted { ($0.feedback?.submittedAt ?? .distantPast) > ($1.feedback?.submittedAt ?? .distantPast) }
    }

    // MARK: - Instructions (shared recipient record)

    private func mutateRecipient(_ id: UUID, _ body: (inout Recipient) -> Void) {
        guard let i = recipients.firstIndex(where: { $0.id == id }) else { return }
        body(&recipients[i])
    }

    var recipientsNeedingReview: [Recipient] { recipients.filter(\.needsReview) }

    /// A volunteer reports that an instruction looks wrong. It stays pending
    /// (and visible next to the current one) until the coordinator confirms.
    func suggestInstruction(recipientID: UUID, kind: InstructionKind, text: String, author: String) {
        let note = InstructionNote(kind: kind, text: text, status: .pending, source: .volunteer,
                                   author: author, createdAt: .now)
        mutateRecipient(recipientID) { $0.notes.append(note) }
        sync { try await supabase.from("instruction_notes").insert(note.row(recipientID: recipientID)).execute() }
    }

    /// Supersedes every other active note of `kind` on the server.
    private func supersedeOthers(recipientID: UUID, kind: InstructionKind, except keep: UUID?) async throws {
        var query = try supabase.from("instruction_notes")
            .update(["status": AnyJSON.string(NoteStatus.superseded.rawValue)])
            .eq("recipient_id", value: recipientID)
            .eq("kind", value: kind.rawValue)
            .neq("status", value: NoteStatus.superseded.rawValue)
        if let keep { query = query.neq("id", value: keep) }
        try await query.execute()
    }

    /// Coordinator keeps one existing note; every other active note of that kind is superseded.
    func confirm(noteID: UUID, recipientID: UUID, by name: String) {
        guard let kind = recipient(recipientID)?.notes.first(where: { $0.id == noteID })?.kind else { return }
        let now = Date.now
        mutateRecipient(recipientID) { r in
            for i in r.notes.indices where r.notes[i].kind == kind && r.notes[i].status != .superseded {
                if r.notes[i].id == noteID {
                    r.notes[i].status = .confirmed
                    r.notes[i].confirmedBy = name
                    r.notes[i].confirmedAt = now
                } else {
                    r.notes[i].status = .superseded
                }
            }
        }
        sync {
            try await self.supersedeOthers(recipientID: recipientID, kind: kind, except: noteID)
            try await supabase.from("instruction_notes")
                .update(["status": .string(NoteStatus.confirmed.rawValue), "confirmed_by": .string(name),
                         "confirmed_at": .date(now)] as [String: AnyJSON])
                .eq("id", value: noteID)
                .execute()
        }
    }

    /// Coordinator publishes a new confirmed instruction, replacing the current ones of that kind.
    func publish(recipientID: UUID, kind: InstructionKind, text: String, source: NoteSource,
                 originalText: String?, by name: String) {
        let note = InstructionNote(kind: kind, text: text, status: .confirmed, source: source, author: name,
                                   createdAt: .now, confirmedBy: name, confirmedAt: .now, originalText: originalText)
        mutateRecipient(recipientID) { r in
            for i in r.notes.indices where r.notes[i].kind == kind && r.notes[i].status != .superseded {
                r.notes[i].status = .superseded
            }
            r.notes.append(note)
        }
        sync {
            try await self.supersedeOthers(recipientID: recipientID, kind: kind, except: nil)
            try await supabase.from("instruction_notes").insert(note.row(recipientID: recipientID)).execute()
        }
    }

    func dismiss(noteID: UUID, recipientID: UUID) {
        mutateRecipient(recipientID) { r in
            if let i = r.notes.firstIndex(where: { $0.id == noteID }) { r.notes[i].status = .superseded }
        }
        sync {
            try await supabase.from("instruction_notes")
                .update(["status": AnyJSON.string(NoteStatus.superseded.rawValue)])
                .eq("id", value: noteID)
                .execute()
        }
    }

    func updateDetails(recipientID: UUID, dietary: [String], accessibility: [String]) {
        mutateRecipient(recipientID) {
            $0.dietaryNotes = dietary
            $0.accessibilityNotes = accessibility
        }
        sync {
            try await supabase.from("recipients")
                .update(["dietary_notes": .array(dietary.map(AnyJSON.string)),
                         "accessibility_notes": .array(accessibility.map(AnyJSON.string))] as [String: AnyJSON])
                .eq("id", value: recipientID)
                .execute()
        }
    }

    // MARK: - Demo data (coordinators)

    /// Replaces all routes, recipients, shifts and reports with the fictional demo set,
    /// dated relative to today. Demo people are matched to existing profiles by email.
    func loadDemoData() async {
        guard isCoordinator else { return }
        isWorking = true
        defer { isWorking = false }
        do {
            let none = "00000000-0000-0000-0000-000000000000"
            try await supabase.from("delivery_reports").delete().neq("id", value: none).execute()
            try await supabase.from("shifts").delete().neq("id", value: none).execute()
            try await supabase.from("routes").delete().neq("id", value: none).execute()
            try await supabase.from("recipients").delete().neq("id", value: none).execute()

            let existing = Dictionary(people.map { ($0.email.lowercased(), $0.id) }, uniquingKeysWith: { a, _ in a })
            let data = SampleData.make(existingIDs: existing)

            try await supabase.from("profiles").upsert(data.people.map(\.write), onConflict: "id").execute()
            try await supabase.from("recipients").insert(data.recipients.map(\.row)).execute()
            let notes = data.recipients.flatMap { r in r.notes.map { $0.row(recipientID: r.id) } }
            try await supabase.from("instruction_notes").insert(notes).execute()
            try await supabase.from("routes").insert(data.routes.map(\.row)).execute()
            try await supabase.from("shifts").insert(data.shifts.map(\.row)).execute()
            try await supabase.from("delivery_reports").insert(data.reports.map(\.row)).execute()
        } catch {
            show(error)
        }
        await reload()
    }
}

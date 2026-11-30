import Foundation
import Supabase

enum SupabaseConfig {
    static let url = URL(string: "https://ieimbjeewtisktomsuws.supabase.co")!
    /// Publishable (client-side) key. Safe to ship in the app; row-level security protects the data.
    static let publishableKey = "sb_publishable_X0ryeCz7Dms_A1sfzVrnAg_km9oDlWa"
}

let supabase = SupabaseClient(
    supabaseURL: SupabaseConfig.url,
    supabaseKey: SupabaseConfig.publishableKey,
    options: SupabaseClientOptions(auth: .init(emitLocalSessionAsInitialSession: true))
)

/// Database row shapes (snake_case, matching `supabase/migrations`), mapped to and from the app models.
enum Rows {
    struct Profile: Codable {
        var id: UUID
        var user_id: UUID?
        var name: String
        var email: String
        var phone: String
        var role: String
        var availability: [DayAvailability]
        var availability_note: String
    }

    /// Profile fields a write may set — never `user_id`, which only the sign-up trigger links.
    struct ProfileWrite: Encodable {
        var id: UUID
        var name: String
        var email: String
        var phone: String
        var role: String
        var availability: [DayAvailability]
        var availability_note: String
    }

    struct Recipient: Codable {
        var id: UUID
        var first_name: String
        var last_initial: String
        var address: String
        var unit: String?
        var latitude: Double
        var longitude: Double
        var phone: String
        var emergency_contact: String
        var meal_type: String
        var meal_count: Int
        var dietary_notes: [String]
        var accessibility_notes: [String]
    }

    struct Note: Codable {
        var id: UUID
        var recipient_id: UUID
        var kind: String
        var text: String
        var status: String
        var source: String
        var author: String
        var created_at: Date?
        var confirmed_by: String?
        var confirmed_at: Date?
        var original_text: String?
    }

    struct Route: Codable {
        var id: UUID
        var number: Int
        var area: String
        var stop_ids: [UUID]
        var estimated_minutes: Int
    }

    struct Shift: Codable {
        var id: UUID
        var route_id: UUID
        var date: Date
        var volunteer_id: UUID?
        var swap_request: SwapRequest?
        var claimant_id: UUID?
        var checked_in_at: Date?
        var completed_at: Date?
        var feedback: ShiftFeedback?
    }

    struct Report: Codable {
        var id: UUID
        var shift_id: UUID
        var recipient_id: UUID
        var volunteer_id: UUID?
        var outcome: String
        var note: String
        var timestamp: Date
        var needs_follow_up: Bool
        var resolved_at: Date?
        var resolution: String?
    }

    // RPC parameters
    struct ShiftParam: Encodable { var shift_id: UUID }
    struct SwapParams: Encodable { var shift_id: UUID; var reason: String; var preferred_date: Date? }
    struct CompleteParams: Encodable { var shift_id: UUID; var feedback: ShiftFeedback? }
}

// MARK: - Mapping

extension Person {
    init(_ row: Rows.Profile) {
        var days = DayAvailability.week()
        for day in row.availability {
            if let i = days.firstIndex(where: { $0.weekday == day.weekday }) { days[i] = day }
        }
        self.init(id: row.id, userID: row.user_id, name: row.name, email: row.email, phone: row.phone,
                  role: Role(rawValue: row.role) ?? .volunteer, availability: days,
                  availabilityNote: row.availability_note)
    }

    var write: Rows.ProfileWrite {
        .init(id: id, name: name, email: email.lowercased(), phone: phone, role: role.rawValue,
              availability: availability, availability_note: availabilityNote)
    }
}

extension Recipient {
    init(_ row: Rows.Recipient, notes: [InstructionNote]) {
        self.init(id: row.id, firstName: row.first_name, lastInitial: row.last_initial, address: row.address,
                  unit: row.unit, latitude: row.latitude, longitude: row.longitude, phone: row.phone,
                  emergencyContact: row.emergency_contact, mealType: MealType(rawValue: row.meal_type) ?? .withMilk,
                  mealCount: row.meal_count, dietaryNotes: row.dietary_notes,
                  accessibilityNotes: row.accessibility_notes, notes: notes)
    }

    var row: Rows.Recipient {
        .init(id: id, first_name: firstName, last_initial: lastInitial, address: address, unit: unit,
              latitude: latitude, longitude: longitude, phone: phone, emergency_contact: emergencyContact,
              meal_type: mealType.rawValue, meal_count: mealCount, dietary_notes: dietaryNotes,
              accessibility_notes: accessibilityNotes)
    }
}

extension InstructionNote {
    init?(_ row: Rows.Note) {
        guard let kind = InstructionKind(rawValue: row.kind),
              let status = NoteStatus(rawValue: row.status),
              let source = NoteSource(rawValue: row.source) else { return nil }
        self.init(id: row.id, kind: kind, text: row.text, status: status, source: source, author: row.author,
                  createdAt: row.created_at, confirmedBy: row.confirmed_by, confirmedAt: row.confirmed_at,
                  originalText: row.original_text)
    }

    func row(recipientID: UUID) -> Rows.Note {
        .init(id: id, recipient_id: recipientID, kind: kind.rawValue, text: text, status: status.rawValue,
              source: source.rawValue, author: author, created_at: createdAt, confirmed_by: confirmedBy,
              confirmed_at: confirmedAt, original_text: originalText)
    }
}

extension Route {
    init(_ row: Rows.Route) {
        self.init(id: row.id, number: row.number, area: row.area, stopIDs: row.stop_ids,
                  estimatedMinutes: row.estimated_minutes)
    }

    var row: Rows.Route {
        .init(id: id, number: number, area: area, stop_ids: stopIDs, estimated_minutes: estimatedMinutes)
    }
}

extension Shift {
    init(_ row: Rows.Shift) {
        self.init(id: row.id, routeID: row.route_id, date: row.date, volunteerID: row.volunteer_id,
                  swapRequest: row.swap_request, claimantID: row.claimant_id, checkedInAt: row.checked_in_at,
                  completedAt: row.completed_at, feedback: row.feedback)
    }

    var row: Rows.Shift {
        .init(id: id, route_id: routeID, date: date, volunteer_id: volunteerID, swap_request: swapRequest,
              claimant_id: claimantID, checked_in_at: checkedInAt, completed_at: completedAt, feedback: feedback)
    }
}

extension DeliveryReport {
    init?(_ row: Rows.Report) {
        guard let outcome = DeliveryOutcome(rawValue: row.outcome) else { return nil }
        self.init(id: row.id, shiftID: row.shift_id, recipientID: row.recipient_id, volunteerID: row.volunteer_id,
                  outcome: outcome, note: row.note, timestamp: row.timestamp, needsFollowUp: row.needs_follow_up,
                  resolvedAt: row.resolved_at, resolution: row.resolution)
    }

    var row: Rows.Report {
        .init(id: id, shift_id: shiftID, recipient_id: recipientID, volunteer_id: volunteerID,
              outcome: outcome.rawValue, note: note, timestamp: timestamp, needs_follow_up: needsFollowUp,
              resolved_at: resolvedAt, resolution: resolution)
    }
}

// MARK: - JSON helpers for partial updates (explicit nulls)

extension AnyJSON {
    static func id(_ uuid: UUID?) -> AnyJSON { uuid.map { .string($0.uuidString) } ?? .null }
    static func date(_ date: Date?) -> AnyJSON {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return date.map { .string(formatter.string(from: $0)) } ?? .null
    }
    static func text(_ s: String?) -> AnyJSON { s.map { .string($0) } ?? .null }
}

/// Turns Supabase/Auth errors into something a volunteer can read.
func friendlyMessage(_ error: Error) -> String {
    if let auth = error as? AuthError {
        let message = auth.message.lowercased()
        if message.contains("invalid login") { return "That email and password don't match an account." }
        if message.contains("not confirmed") { return "Please confirm your email first — check your inbox for the link." }
        if message.contains("already registered") { return "An account with this email already exists. Try signing in." }
        return auth.message
    }
    if let pg = error as? PostgrestError { return pg.message }
    if (error as? URLError) != nil { return "Can't reach the server. Check your connection and try again." }
    return error.localizedDescription
}

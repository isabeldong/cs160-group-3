import Foundation
import CoreLocation

// MARK: - People

enum Role: String, Codable, CaseIterable, Identifiable {
    case volunteer, coordinator

    var id: String { rawValue }
    var title: String { self == .volunteer ? "Volunteer" : "Coordinator" }
    var icon: String { self == .volunteer ? "car.fill" : "list.bullet.clipboard.fill" }
    var pitch: String {
        switch self {
        case .volunteer: "Deliver meals, check each stop's instructions, and swap shifts."
        case .coordinator: "Keep routes covered, confirm instruction changes, and follow up on problems."
        }
    }
}

struct DayAvailability: Codable, Hashable, Identifiable {
    /// Calendar weekday: 1 = Sunday … 7 = Saturday.
    var weekday: Int
    var isAvailable: Bool
    var note: String = ""

    var id: Int { weekday }
    var name: String { Calendar.current.weekdaySymbols[weekday - 1] }
    var shortName: String { Calendar.current.shortWeekdaySymbols[weekday - 1] }

    /// Monday-first ordering for display.
    var displayOrder: Int { (weekday + 5) % 7 }

    static func week(available: Set<Int> = []) -> [DayAvailability] {
        (1...7)
            .map { DayAvailability(weekday: $0, isAvailable: available.contains($0)) }
            .sorted { $0.displayOrder < $1.displayOrder }
    }
}

struct Person: Identifiable, Codable, Hashable {
    var id = UUID()
    /// The Supabase auth user this profile belongs to (nil for people a coordinator added).
    var userID: UUID? = nil
    var name: String
    var email: String
    var phone: String
    var role: Role
    var availability: [DayAvailability] = DayAvailability.week()
    var availabilityNote: String = ""

    var firstName: String { name.split(separator: " ").first.map(String.init) ?? name }
    var shortName: String {
        let parts = name.split(separator: " ")
        guard parts.count > 1, let last = parts.last?.first else { return name }
        return "\(parts[0]) \(last)."
    }
    var initials: String {
        name.split(separator: " ").prefix(2).compactMap { $0.first }.map(String.init).joined()
    }

    func isAvailable(on date: Date) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: date)
        return availability.first { $0.weekday == weekday }?.isAvailable ?? false
    }

    func availabilityNote(on date: Date) -> String? {
        let weekday = Calendar.current.component(.weekday, from: date)
        let note = availability.first { $0.weekday == weekday }?.note ?? ""
        return note.isEmpty ? nil : note
    }
}

// MARK: - Instructions

enum InstructionKind: String, Codable, CaseIterable, Identifiable {
    case entry, dropOff, communication, noAnswer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .entry: "How to get in"
        case .dropOff: "Drop-off"
        case .communication: "At the door"
        case .noAnswer: "If no one answers"
        }
    }

    var icon: String {
        switch self {
        case .entry: "key.fill"
        case .dropOff: "bag.fill"
        case .communication: "person.wave.2.fill"
        case .noAnswer: "phone.arrow.up.right.fill"
        }
    }
}

enum NoteStatus: String, Codable {
    case confirmed, pending, superseded
}

enum NoteSource: String, Codable {
    case coordinator, volunteer, routeSheet, handwritten, aiDraft

    var label: String {
        switch self {
        case .coordinator: "Coordinator"
        case .volunteer: "Volunteer report"
        case .routeSheet: "Printed route sheet"
        case .handwritten: "Handwritten note"
        case .aiDraft: "Drafted from voice note"
        }
    }

    var icon: String {
        switch self {
        case .coordinator: "person.badge.shield.checkmark.fill"
        case .volunteer: "car.fill"
        case .routeSheet: "doc.text.fill"
        case .handwritten: "pencil.and.scribble"
        case .aiDraft: "waveform"
        }
    }
}

struct InstructionNote: Identifiable, Codable, Hashable {
    var id = UUID()
    var kind: InstructionKind
    var text: String
    var status: NoteStatus
    var source: NoteSource
    var author: String
    /// `nil` means the note was never dated (common with paper route sheets).
    var createdAt: Date?
    var confirmedBy: String?
    var confirmedAt: Date?
    /// The raw transcript or rough note an AI draft came from, kept for reference.
    var originalText: String?
}

/// What a volunteer should see for one kind of instruction.
enum InstructionState {
    case confirmed(InstructionNote)
    case unconfirmed(InstructionNote)
    case conflict([InstructionNote])
    case missing

    var needsReview: Bool {
        switch self {
        case .conflict, .unconfirmed: true
        default: false
        }
    }
}

// MARK: - Recipients & routes

enum MealType: String, Codable, CaseIterable {
    case withMilk = "With milk"
    case withoutMilk = "Without milk"
}

struct Recipient: Identifiable, Codable, Hashable {
    var id = UUID()
    var firstName: String
    var lastInitial: String
    var address: String
    var unit: String?
    var latitude: Double
    var longitude: Double
    var phone: String
    var emergencyContact: String
    var mealType: MealType
    var mealCount: Int = 1
    var dietaryNotes: [String] = []
    var accessibilityNotes: [String] = []
    var notes: [InstructionNote] = []

    var displayName: String { "\(firstName) \(lastInitial)." }
    var fullAddress: String {
        guard let unit, !unit.isEmpty else { return address }
        return "\(address), \(unit)"
    }
    var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }

    func activeNotes(_ kind: InstructionKind) -> [InstructionNote] {
        notes.filter { $0.kind == kind && $0.status != .superseded }
    }

    func state(_ kind: InstructionKind) -> InstructionState {
        let active = activeNotes(kind)
        switch active.count {
        case 0: return .missing
        case 1: return active[0].status == .confirmed ? .confirmed(active[0]) : .unconfirmed(active[0])
        default: return .conflict(active)
        }
    }

    var needsReview: Bool {
        InstructionKind.allCases.contains { state($0).needsReview }
    }

    var reviewCount: Int {
        InstructionKind.allCases.filter { state($0).needsReview }.count
    }

    /// One-line summary for lists: the confirmed entry instruction, else drop-off.
    var headline: String? {
        for kind in [InstructionKind.entry, .dropOff] {
            if case .confirmed(let note) = state(kind) { return note.text }
        }
        return nil
    }
}

struct Route: Identifiable, Codable, Hashable {
    var id = UUID()
    var number: Int
    var area: String
    var stopIDs: [UUID]
    var estimatedMinutes: Int

    var name: String { "Route \(number)" }
    var title: String { "Route \(number) · \(area)" }
}

// MARK: - Shifts

struct SwapRequest: Codable, Hashable {
    var reason: String
    var preferredDate: Date?
    var requestedAt: Date
}

enum FeedbackRating: String, Codable, CaseIterable, Identifiable {
    case smooth, someIssues, difficult
    var id: String { rawValue }
    var title: String {
        switch self {
        case .smooth: "Smooth"
        case .someIssues: "A few issues"
        case .difficult: "Difficult"
        }
    }
    var icon: String {
        switch self {
        case .smooth: "face.smiling.inverse"
        case .someIssues: "exclamationmark.bubble.fill"
        case .difficult: "cloud.rain.fill"
        }
    }
}

struct ShiftFeedback: Codable, Hashable {
    var rating: FeedbackRating
    var comment: String
    var submittedAt: Date
}

enum Coverage {
    case covered, swapRequested, awaitingApproval, open

    var title: String {
        switch self {
        case .covered: "Covered"
        case .swapRequested: "Swap requested"
        case .awaitingApproval: "Awaiting approval"
        case .open: "Needs coverage"
        }
    }

    var icon: String {
        switch self {
        case .covered: "checkmark.circle.fill"
        case .swapRequested: "arrow.triangle.swap"
        case .awaitingApproval: "hourglass"
        case .open: "exclamationmark.circle.fill"
        }
    }

    var needsAttention: Bool { self != .covered }
}

struct Shift: Identifiable, Codable, Hashable {
    var id = UUID()
    var routeID: UUID
    /// Start of the delivery day.
    var date: Date
    var volunteerID: UUID?
    var swapRequest: SwapRequest?
    /// A volunteer who offered to take this shift; the coordinator confirms.
    var claimantID: UUID?
    var checkedInAt: Date?
    var completedAt: Date?
    var feedback: ShiftFeedback?

    var coverage: Coverage {
        if claimantID != nil { return .awaitingApproval }
        if volunteerID == nil { return .open }
        if swapRequest != nil { return .swapRequested }
        return .covered
    }

    var isToday: Bool { Calendar.current.isDateInToday(date) }
    var isPast: Bool { date < Calendar.current.startOfDay(for: .now) }
}

// MARK: - Deliveries

enum DeliveryOutcome: String, Codable, CaseIterable, Identifiable {
    case handedToRecipient, leftAtDropOff, noAnswer, couldNotAccess, wellnessConcern, other

    var id: String { rawValue }

    static let delivered: [DeliveryOutcome] = [.handedToRecipient, .leftAtDropOff]
    static let problems: [DeliveryOutcome] = [.noAnswer, .couldNotAccess, .wellnessConcern, .other]

    var title: String {
        switch self {
        case .handedToRecipient: "Handed to recipient"
        case .leftAtDropOff: "Left at drop-off spot"
        case .noAnswer: "No one answered"
        case .couldNotAccess: "Couldn't get in"
        case .wellnessConcern: "Concern about recipient"
        case .other: "Something else"
        }
    }

    var icon: String {
        switch self {
        case .handedToRecipient: "hand.raised.fill"
        case .leftAtDropOff: "shippingbox.fill"
        case .noAnswer: "bell.slash.fill"
        case .couldNotAccess: "lock.fill"
        case .wellnessConcern: "heart.text.square.fill"
        case .other: "ellipsis.bubble.fill"
        }
    }

    var isDelivered: Bool {
        switch self {
        case .handedToRecipient, .leftAtDropOff, .wellnessConcern: true
        default: false
        }
    }

    var needsFollowUp: Bool { !Self.delivered.contains(self) }

    /// Program guidance shown right after the volunteer picks this outcome.
    var nextStep: String? {
        switch self {
        case .noAnswer, .couldNotAccess:
            "Keep the meal with you and continue your route. The coordinator will follow up, and this stop will stay on your list to come back to."
        case .wellnessConcern:
            "If anyone needs urgent help, call 911 first. Then let the coordinator know what you saw."
        default: nil
        }
    }
}

struct DeliveryReport: Identifiable, Codable, Hashable {
    var id = UUID()
    var shiftID: UUID
    var recipientID: UUID
    var volunteerID: UUID?
    var outcome: DeliveryOutcome
    var note: String
    var timestamp: Date
    var needsFollowUp: Bool
    var resolvedAt: Date?
    var resolution: String?

    var isOpen: Bool { needsFollowUp && resolvedAt == nil }
}

// MARK: - Program-wide guidance

enum Program {
    static let name = "East Bay Meals on Wheels"
    static let pickupSite = "North Berkeley pickup site"
    static let pickupTime = "9:30 AM"
    static let deliveryWindow = "10 AM – 1 PM"

    static let noAnswerSteps = [
        "Knock, then call the recipient once.",
        "Still no answer? Call the coordinator.",
        "Keep the meal with you and continue your route. The office will follow up.",
    ]

    static let guidelines: [(icon: String, text: String)] = [
        ("clock.fill", "Deliver between \(deliveryWindow). Record the time of each delivery — some clients rely on that record."),
        ("cross.case.fill", "If someone needs urgent help, call 911 first, then the coordinator."),
        ("lock.shield.fill", "Recipient details are only for your assigned deliveries. Don't share or screenshot them."),
        ("bubble.left.and.bubble.right.fill", "Unsure about an instruction? Ask the coordinator instead of guessing."),
    ]
}

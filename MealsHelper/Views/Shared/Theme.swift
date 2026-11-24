import SwiftUI

enum Theme {
    static let accent = Color.accentColor
    static let attention = Color(red: 0.91, green: 0.47, blue: 0.16)
    static let confirmed = Color(red: 0.16, green: 0.60, blue: 0.36)
    static let danger = Color(red: 0.84, green: 0.23, blue: 0.22)
    static let pending = Color(red: 0.36, green: 0.42, blue: 0.85)
    static let card = Color(.secondarySystemGroupedBackground)
    static let background = Color(.systemGroupedBackground)
    static let radius: CGFloat = 20
}

extension Coverage {
    var color: Color {
        switch self {
        case .covered: Theme.confirmed
        case .swapRequested: Theme.attention
        case .awaitingApproval: Theme.pending
        case .open: Theme.danger
        }
    }
}

extension DeliveryOutcome {
    var color: Color {
        switch self {
        case .handedToRecipient, .leftAtDropOff: Theme.confirmed
        case .noAnswer, .couldNotAccess: Theme.attention
        case .wellnessConcern: Theme.danger
        case .other: .secondary
        }
    }
}

// MARK: - Date formatting

extension Date {
    /// "Today", "Tomorrow", "Yesterday", or "Wed, Nov 25".
    var dayTitle: String {
        let cal = Calendar.current
        if cal.isDateInToday(self) { return "Today" }
        if cal.isDateInTomorrow(self) { return "Tomorrow" }
        if cal.isDateInYesterday(self) { return "Yesterday" }
        return formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    var longDay: String { formatted(.dateTime.weekday(.wide).month(.wide).day()) }
    var time: String { formatted(date: .omitted, time: .shortened) }

    /// "today at 10:42 AM", "Nov 20".
    var stamp: String {
        let cal = Calendar.current
        if cal.isDateInToday(self) { return "today at \(time)" }
        if cal.isDateInYesterday(self) { return "yesterday at \(time)" }
        return formatted(.dateTime.month(.abbreviated).day())
    }
}

// MARK: - Phone & maps

enum Links {
    static func phone(_ number: String) -> URL? {
        let digits = number.filter { $0.isNumber || $0 == "+" }
        return URL(string: "tel:\(digits)")
    }

    static func directions(to recipient: Recipient) -> URL? {
        let q = recipient.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "http://maps.apple.com/?daddr=\(recipient.latitude),\(recipient.longitude)&q=\(q)&dirflg=d")
    }
}

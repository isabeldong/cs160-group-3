import SwiftUI

// MARK: - Containers

struct Card<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: .rect(cornerRadius: Theme.radius))
    }
}

struct SectionTitle: View {
    var title: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.title3.bold())
            Spacer()
            if let trailing { Text(trailing).font(.subheadline).foregroundStyle(.secondary) }
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
    }
}

// MARK: - Labels

struct Pill: View {
    var text: String
    var icon: String? = nil
    var color: Color = .secondary

    var body: some View {
        HStack(spacing: 4) {
            if let icon { Image(systemName: icon).imageScale(.small) }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .foregroundStyle(color)
        .background(color.opacity(0.14), in: .capsule)
    }
}

struct CoveragePill: View {
    var coverage: Coverage
    var body: some View { Pill(text: coverage.title, icon: coverage.icon, color: coverage.color) }
}

struct Avatar: View {
    var initials: String
    var size: CGFloat = 40
    var color: Color = Theme.accent

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.38, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color.gradient, in: .circle)
    }
}

struct IconBadge: View {
    var systemName: String
    var color: Color = Theme.accent
    var size: CGFloat = 36

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: size, height: size)
            .background(color.opacity(0.14), in: .rect(cornerRadius: size * 0.3))
    }
}

struct StopNumber: View {
    var number: Int
    var report: DeliveryReport?
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            Circle().fill(fill)
            if let report {
                Image(systemName: report.outcome.isDelivered ? "checkmark" : "arrow.uturn.backward")
                    .font(.system(size: size * 0.42, weight: .bold))
                    .foregroundStyle(.white)
            } else {
                Text("\(number)")
                    .font(.system(size: size * 0.45, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
    }

    private var fill: Color {
        guard let report else { return Theme.accent }
        return report.outcome.isDelivered ? Theme.confirmed : Theme.attention
    }
}

// MARK: - Buttons

struct BigButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary, danger }
    var kind: Kind = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 12)
            .foregroundStyle(foreground)
            .background(background, in: .rect(cornerRadius: 16))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .primary: .white
        case .secondary: Theme.accent
        case .danger: Theme.danger
        }
    }

    private var background: Color {
        switch kind {
        case .primary: Theme.accent
        case .secondary: Theme.accent.opacity(0.12)
        case .danger: Theme.danger.opacity(0.12)
        }
    }
}

extension ButtonStyle where Self == BigButtonStyle {
    static var bigPrimary: BigButtonStyle { BigButtonStyle(kind: .primary) }
    static var bigSecondary: BigButtonStyle { BigButtonStyle(kind: .secondary) }
    static var bigDanger: BigButtonStyle { BigButtonStyle(kind: .danger) }
}

/// Square quick-action tile (navigate, call, …). Large enough for a thumb with full hands.
struct QuickAction: View {
    var title: String
    var icon: String
    var color: Color = Theme.accent
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title2.weight(.semibold))
                Text(title).font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .foregroundStyle(color)
            .background(color.opacity(0.12), in: .rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Instructions

/// "Confirmed by Dana R. · Nov 20" provenance line.
struct ProvenanceLine: View {
    var note: InstructionNote

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).imageScale(.small)
            Text(text)
        }
        .font(.caption)
        .foregroundStyle(color)
    }

    private var icon: String {
        switch note.status {
        case .confirmed: note.confirmedBy == nil ? note.source.icon : "checkmark.seal.fill"
        case .pending: "hourglass"
        case .superseded: "clock.arrow.circlepath"
        }
    }

    private var color: Color {
        switch note.status {
        case .confirmed: note.confirmedBy == nil ? .secondary : Theme.confirmed
        case .pending: Theme.attention
        case .superseded: .secondary
        }
    }

    private var text: String {
        if note.status == .confirmed, let by = note.confirmedBy, let at = note.confirmedAt {
            return "Confirmed by \(shortName(by)) · \(at.stamp)"
        }
        let date = note.createdAt.map { $0.stamp } ?? "undated"
        let who = note.source == .volunteer ? shortName(note.author) : note.source.label
        switch note.status {
        case .pending: return "Not confirmed · \(who) · \(date)"
        default: return "\(who) · \(date)"
        }
    }

    private func shortName(_ name: String) -> String {
        let parts = name.split(separator: " ")
        guard parts.count > 1, let last = parts.last?.first else { return name }
        return "\(parts[0]) \(last)."
    }
}

/// Shows one instruction kind for a recipient, including conflicts side by side.
struct InstructionView: View {
    var recipient: Recipient
    var kind: InstructionKind
    var large = false
    var showTitle = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showTitle {
                Label(kind.title.uppercased(), systemImage: kind.icon)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            switch recipient.state(kind) {
            case .confirmed(let note):
                Text(note.text).font(large ? .title3.weight(.semibold) : .body)
                ProvenanceLine(note: note)
            case .unconfirmed(let note):
                Text(note.text).font(large ? .title3.weight(.semibold) : .body)
                ProvenanceLine(note: note)
            case .conflict(let notes):
                ConflictView(notes: notes, large: large)
            case .missing:
                Text("No instruction on file. Ask the coordinator if you're unsure.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ConflictView: View {
    var notes: [InstructionNote]
    var large = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("These notes disagree — check with the coordinator", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.attention)
            ForEach(notes) { note in
                VStack(alignment: .leading, spacing: 4) {
                    Text(note.text).font(large ? .headline : .body)
                    ProvenanceLine(note: note)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.attention.opacity(0.08), in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.attention.opacity(0.25)))
            }
        }
    }
}

struct TagList: View {
    var items: [String]
    var icon: String
    var color: Color

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(items, id: \.self) { item in
                Pill(text: item, icon: icon, color: color)
            }
        }
    }
}

/// Simple wrapping layout for tags.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, width: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: maxWidth.isFinite ? maxWidth : nil, height: nil))
            if x + size.width > maxWidth + 0.5, x > 0 {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            x += size.width + spacing
            width = max(width, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        let limit = ProposedViewSize(width: bounds.width, height: nil)
        for view in subviews {
            let size = view.sizeThatFits(limit)
            if x + size.width > bounds.maxX + 0.5, x > bounds.minX {
                x = bounds.minX; y += rowHeight + spacing; rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - Progress

struct ProgressRing: View {
    var progress: Double
    var lineWidth: CGFloat = 8
    var color: Color = Theme.accent

    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, min(progress, 1)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(duration: 0.5), value: progress)
        }
    }
}

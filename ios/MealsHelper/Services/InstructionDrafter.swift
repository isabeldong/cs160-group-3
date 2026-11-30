import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// Turns a coordinator's rough or spoken note into short draft instructions.
/// Drafts are never published on their own — the coordinator edits and confirms them.
enum InstructionDrafter {
    struct Result {
        var drafts: [InstructionKind: String]
        var usedOnDeviceModel: Bool
    }

    static var isModelAvailable: Bool {
        #if canImport(FoundationModels)
        if case .available = SystemLanguageModel.default.availability { return true }
        #endif
        return false
    }

    static func draft(from raw: String, recipientName: String) async -> Result {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return Result(drafts: [:], usedOnDeviceModel: false) }

        #if canImport(FoundationModels)
        if isModelAvailable {
            do {
                let session = LanguageModelSession(instructions: """
                    You help a Meals on Wheels coordinator turn a rough spoken note about one recipient \
                    into short, plain delivery instructions that a volunteer can read in a few seconds. \
                    Use only facts stated in the note. Never invent door codes, locations, names, or steps. \
                    Write each instruction as one or two short imperative sentences. \
                    Use an empty string for anything the note does not mention.
                    """)
                let response = try await session.respond(
                    to: "Recipient: \(recipientName)\nCoordinator's note: \(trimmed)",
                    generating: GeneratedInstructions.self)
                let g = response.content
                var drafts: [InstructionKind: String] = [:]
                for (kind, text) in [(InstructionKind.entry, g.entry), (.dropOff, g.dropOff),
                                     (.communication, g.communication), (.noAnswer, g.noAnswer)] {
                    let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !clean.isEmpty { drafts[kind] = clean }
                }
                if !drafts.isEmpty { return Result(drafts: drafts, usedOnDeviceModel: true) }
            } catch {
                // Fall through to the rules-based draft.
            }
        }
        #endif

        return Result(drafts: heuristicDraft(trimmed), usedOnDeviceModel: false)
    }

    // MARK: - Rules-based fallback

    private static let fillers = ["um", "uh", "like", "you know", "so", "basically", "okay", "ok"]

    private static let keywords: [(InstructionKind, [String])] = [
        (.noAnswer, ["no answer", "doesn't answer", "does not answer", "not home", "not there", "no one answers", "nobody answers"]),
        (.entry, ["gate", "code", "buzz", "entrance", "door is locked", "lobby", "key", "side door", "front door", "back door", "ramp", "elevator", "stairs", "keypad"]),
        (.dropOff, ["leave", "drop", "porch", "table", "cooler", "hand it", "hand the", "hand to", "chair", "mat", "doorstep"]),
        (.communication, ["hear", "deaf", "speak", "spanish", "language", "knock", "call her", "call him", "call ahead", "ring", "wait"]),
    ]

    static func heuristicDraft(_ raw: String) -> [InstructionKind: String] {
        let sentences = raw
            .replacingOccurrences(of: " and then ", with: ". ")
            .components(separatedBy: CharacterSet(charactersIn: ".!?\n"))
            .map(clean)
            .filter { $0.count > 3 }

        var buckets: [InstructionKind: [String]] = [:]
        for sentence in sentences {
            let lower = sentence.lowercased()
            let kind = keywords.first { _, words in words.contains { lower.contains($0) } }?.0 ?? .dropOff
            buckets[kind, default: []].append(sentence)
        }
        return buckets.mapValues { $0.map { $0 + "." }.joined(separator: " ") }
    }

    private static func clean(_ sentence: String) -> String {
        var words = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: " ")
            .filter { !$0.isEmpty }
        while let first = words.first?.lowercased().trimmingCharacters(in: .punctuationCharacters),
              fillers.contains(first) {
            words.removeFirst()
        }
        var text = words.joined(separator: " ")
        for filler in [" um ", " uh ", " you know "] {
            text = text.replacingOccurrences(of: filler, with: " ", options: .caseInsensitive)
        }
        text = text.trimmingCharacters(in: CharacterSet(charactersIn: ", ").union(.whitespaces))
        guard let first = text.first else { return text }
        return first.uppercased() + text.dropFirst()
    }
}

#if canImport(FoundationModels)
@Generable
struct GeneratedInstructions {
    @Guide(description: "How the volunteer gets into the building or property: which entrance, gate, door code, buzzer, or key. Empty string if not mentioned.")
    var entry: String

    @Guide(description: "Where and how to leave or hand off the meal. Empty string if not mentioned.")
    var dropOff: String

    @Guide(description: "How to communicate with the recipient at the door: knocking, calling ahead, hearing, language. Empty string if not mentioned.")
    var communication: String

    @Guide(description: "What the volunteer should do if the recipient does not answer. Empty string if not mentioned.")
    var noAnswer: String
}
#endif

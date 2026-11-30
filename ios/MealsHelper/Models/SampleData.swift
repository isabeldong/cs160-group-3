import Foundation

/// Fictional demo data. Names, phone numbers (555) and recipients are made up;
/// the situations come from the interview findings (locked lobbies, undated
/// conflicting notes, keys thrown from a window, cancelled shifts, etc.).
struct SampleData {
    var people: [Person]
    var recipients: [Recipient]
    var routes: [Route]
    var shifts: [Shift]
    var reports: [DeliveryReport]

    static let coordinatorEmail = "dana@demo.org"
    static let volunteerEmail = "jordan@demo.org"
    /// Password of the demo sign-ins created by `supabase/migrations/*_demo_accounts.sql`.
    static let demoPassword = "mealsdemo"

    /// - Parameter existingIDs: profile ids already in the database, by email, so demo
    ///   people line up with existing accounts instead of duplicating them.
    static func make(now: Date = .now, existingIDs: [String: UUID] = [:]) -> SampleData {
        func idFor(_ email: String) -> UUID { existingIDs[email] ?? UUID() }
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: today)! }
        func ago(days: Int, hour: Int = 15) -> Date {
            cal.date(bySettingHour: hour, minute: 10, second: 0, of: day(-days))!
        }

        // MARK: People
        let dana = Person(id: idFor(coordinatorEmail), name: "Dana Reyes", email: coordinatorEmail, phone: "(510) 555-0142", role: .coordinator)
        var jordan = Person(id: idFor(volunteerEmail), name: "Jordan Lee", email: volunteerEmail, phone: "(510) 555-0118", role: .volunteer,
                            availability: DayAvailability.week(available: [2, 4, 6, 7]),
                            availabilityNote: "Prefers North Berkeley routes.")
        jordan.availability = jordan.availability.map { d in
            var d = d; if d.weekday == 7 { d.note = "Before noon" }; return d
        }
        let sam = Person(id: idFor("sam@demo.org"), name: "Sam Patel", email: "sam@demo.org", phone: "(510) 555-0163", role: .volunteer,
                         availability: DayAvailability.week(available: [3, 5, 7]))
        let priya = Person(id: idFor("priya@demo.org"), name: "Priya Nair", email: "priya@demo.org", phone: "(510) 555-0177", role: .volunteer,
                           availability: DayAvailability.week(available: [2, 3, 4, 5, 6]),
                           availabilityNote: "Away Dec 20 – Jan 3.")
        let marcus = Person(id: idFor("marcus@demo.org"), name: "Marcus Chen", email: "marcus@demo.org", phone: "(510) 555-0109", role: .volunteer,
                            availability: DayAvailability.week(available: [2, 3, 4]))
        var elena = Person(id: idFor("elena@demo.org"), name: "Elena García", email: "elena@demo.org", phone: "(510) 555-0185", role: .volunteer,
                           availability: DayAvailability.week(available: [3, 4, 5, 6]),
                           availabilityNote: "Delivers by bike — shorter routes work best.")
        elena.availability = elena.availability.map { d in
            var d = d; if d.weekday == 6 { d.note = "After 10:30" }; return d
        }
        let tom = Person(id: idFor("tom@demo.org"), name: "Tom Becker", email: "tom@demo.org", phone: "(510) 555-0131", role: .volunteer,
                         availability: DayAvailability.week(available: [1, 2, 7]))

        // MARK: Recipients
        func confirmed(_ kind: InstructionKind, _ text: String, daysAgo: Int, source: NoteSource = .coordinator) -> InstructionNote {
            InstructionNote(kind: kind, text: text, status: .confirmed, source: source, author: dana.name,
                            createdAt: ago(days: daysAgo), confirmedBy: dana.name, confirmedAt: ago(days: daysAgo))
        }

        let margaret = Recipient(
            firstName: "Margaret", lastInitial: "H", address: "1520 Walnut St",
            latitude: 37.8790, longitude: -122.2672, phone: "(510) 555-0201",
            emergencyContact: "Daughter · (510) 555-0291", mealType: .withMilk,
            dietaryNotes: ["Diabetic-friendly meal"], accessibilityNotes: ["Hard of hearing"],
            notes: [
                confirmed(.entry, "Front gate latch sticks — lift it, then push.", daysAgo: 40),
                confirmed(.dropOff, "Hand the meal to Margaret at the front door.", daysAgo: 40),
                confirmed(.communication, "Knock firmly and wait a full minute. Speak clearly and face her.", daysAgo: 12),
            ])

        let harold = Recipient(
            firstName: "Harold", lastInitial: "K", address: "2025 Vine St", unit: "Apt 2B",
            latitude: 37.8808, longitude: -122.2700, phone: "(510) 555-0202",
            emergencyContact: "Son · (510) 555-0292", mealType: .withoutMilk,
            dietaryNotes: ["Low sodium"], accessibilityNotes: ["Limited mobility — may take a few minutes to reach the door"],
            notes: [
                confirmed(.entry, "Lobby door is locked. Press buzzer 2B; if he doesn't answer, call Harold and he'll buzz you in.", daysAgo: 6),
                confirmed(.dropOff, "Second floor, left of the stairs. Place the meal on the small table just inside his door — bending down is hard for him.", daysAgo: 6),
            ])

        let rosa = Recipient(
            firstName: "Rosa", lastInitial: "M", address: "1600 Shattuck Ave", unit: "Apt 3",
            latitude: 37.8775, longitude: -122.2690, phone: "(510) 555-0203",
            emergencyContact: "Neighbor · (510) 555-0293", mealType: .withMilk,
            notes: [
                InstructionNote(kind: .entry, text: "Use the front entrance.", status: .confirmed, source: .routeSheet,
                                author: "Route sheet", createdAt: nil),
                InstructionNote(kind: .entry, text: "Side door — front is locked now.", status: .pending, source: .handwritten,
                                author: "Unknown", createdAt: nil),
                InstructionNote(kind: .dropOff, text: "Leave at apartment door.", status: .confirmed, source: .routeSheet,
                                author: "Route sheet", createdAt: nil),
            ])

        let walter = Recipient(
            firstName: "Walter", lastInitial: "B", address: "1712 Cedar St", unit: "Unit 3",
            latitude: 37.8770, longitude: -122.2660, phone: "(510) 555-0204",
            emergencyContact: "Caregiver · (510) 555-0294", mealType: .withoutMilk,
            dietaryNotes: ["Vegetarian"],
            notes: [
                confirmed(.entry, "Ring unit 3 and step back from the door — Walter drops the lobby key from the third-floor window.", daysAgo: 21),
                confirmed(.dropOff, "Leave the meal outside unit 3 and return the key through the lobby mail slot.", daysAgo: 21),
            ])

        let alice = Recipient(
            firstName: "Alice", lastInitial: "T", address: "1820 Spruce St",
            latitude: 37.8830, longitude: -122.2715, phone: "(510) 555-0205",
            emergencyContact: "Daughter · (510) 555-0295", mealType: .withMilk,
            dietaryNotes: ["No shellfish"],
            notes: [
                confirmed(.entry, "Side gate on the left. Keypad code 2290.", daysAgo: 30),
                InstructionNote(kind: .entry, text: "Gate code changed — keypad wouldn't take 2290. Alice said the new code is 4417.",
                                status: .pending, source: .volunteer, author: sam.name, createdAt: ago(days: 1, hour: 11)),
                confirmed(.dropOff, "Hand to Alice at the back door.", daysAgo: 30),
                confirmed(.noAnswer, "If no answer, her daughter asked that the meal go in the blue cooler on the porch. Record it in the app.", daysAgo: 9),
            ])

        let james = Recipient(
            firstName: "James", lastInitial: "W", address: "2930 Ellis St",
            latitude: 37.8560, longitude: -122.2650, phone: "(510) 555-0206",
            emergencyContact: "Sister · (510) 555-0296", mealType: .withoutMilk,
            notes: [
                confirmed(.entry, "Friendly dog behind the side gate — use the front walkway only.", daysAgo: 50),
                confirmed(.dropOff, "Hand to James. He usually waits on the porch around 10:30.", daysAgo: 50),
            ])

        let bernice = Recipient(
            firstName: "Bernice", lastInitial: "O", address: "3015 Adeline St", unit: "Unit 412",
            latitude: 37.8545, longitude: -122.2700, phone: "(510) 555-0207",
            emergencyContact: "Case manager · (510) 555-0297", mealType: .withMilk,
            dietaryNotes: ["Soft foods"], accessibilityNotes: ["Uses a walker"],
            notes: [
                confirmed(.entry, "Check in at the manager's office on the ground floor. They badge you to the elevator. Several clients live here.", daysAgo: 15),
                confirmed(.dropOff, "Knock and hand to Bernice — don't leave the meal in the hallway.", daysAgo: 15),
            ])

        let leon = Recipient(
            firstName: "Leon", lastInitial: "F", address: "3015 Adeline St", unit: "Unit 208",
            latitude: 37.8547, longitude: -122.2702, phone: "(510) 555-0208",
            emergencyContact: "Daughter · (510) 555-0298", mealType: .withoutMilk,
            notes: [
                confirmed(.entry, "Same building as Bernice — the manager's office badges you up.", daysAgo: 15),
                confirmed(.dropOff, "Leave on the chair beside his door if he says so through the door.", daysAgo: 15),
            ])

        let gloria = Recipient(
            firstName: "Gloria", lastInitial: "S", address: "1730 Alcatraz Ave",
            latitude: 37.8505, longitude: -122.2640, phone: "(510) 555-0209",
            emergencyContact: "Son · (510) 555-0299", mealType: .withMilk,
            dietaryNotes: ["Low sodium"],
            notes: [
                confirmed(.dropOff, "Hand to Gloria at the front door.", daysAgo: 60),
                confirmed(.communication, "Speaks Spanish. A simple “Buenos días, aquí está su comida” works well.", daysAgo: 60),
            ])

        let frank = Recipient(
            firstName: "Frank", lastInitial: "D", address: "1015 Allston Way", unit: "Apt 5",
            latitude: 37.8680, longitude: -122.2930, phone: "(510) 555-0210",
            emergencyContact: "Friend · (510) 555-0300", mealType: .withoutMilk,
            notes: [
                confirmed(.entry, "Building code 7731#. Updated after a volunteer couldn't get in.", daysAgo: 2),
                confirmed(.dropOff, "Leave at apartment door and knock twice.", daysAgo: 45),
            ])

        let mei = Recipient(
            firstName: "Mei", lastInitial: "L", address: "1240 Addison St",
            latitude: 37.8710, longitude: -122.2880, phone: "(510) 555-0211",
            emergencyContact: "Grandson · (510) 555-0301", mealType: .withMilk,
            dietaryNotes: ["Vegetarian", "No peanuts"],
            notes: [
                confirmed(.communication, "Call her about 5 minutes before you arrive so she can get to the door.", daysAgo: 20),
                confirmed(.dropOff, "Hand to Mei at the door.", daysAgo: 20),
            ])

        let ruth = Recipient(
            firstName: "Ruth", lastInitial: "A", address: "1900 Fifth St",
            latitude: 37.8650, longitude: -122.3000, phone: "(510) 555-0212",
            emergencyContact: "Niece · (510) 555-0302", mealType: .withoutMilk,
            accessibilityNotes: ["Wheelchair user"],
            notes: [
                confirmed(.entry, "Use the ramp on the right side of the building.", daysAgo: 33),
            ])

        let recipients = [margaret, harold, rosa, walter, alice, james, bernice, leon, gloria, frank, mei, ruth]

        // MARK: Routes
        let north = Route(number: 4, area: "North Berkeley",
                          stopIDs: [margaret, harold, rosa, walter, alice].map(\.id), estimatedMinutes: 75)
        let south = Route(number: 7, area: "South Berkeley",
                          stopIDs: [james, bernice, leon, gloria].map(\.id), estimatedMinutes: 65)
        let west = Route(number: 2, area: "West Berkeley",
                         stopIDs: [frank, mei, ruth].map(\.id), estimatedMinutes: 50)
        let routes = [north, south, west]

        // MARK: Shifts
        var shifts: [Shift] = []
        for offset in -3...13 {
            let date = day(offset)

            // North Berkeley: Jordan when available (always today for the demo), otherwise Sam or Tom.
            var n = Shift(routeID: north.id, date: date)
            if offset == 0 || jordan.isAvailable(on: date) { n.volunteerID = jordan.id }
            else if sam.isAvailable(on: date) { n.volunteerID = sam.id }
            else { n.volunteerID = tom.id }

            // South Berkeley: Priya on weekdays, Tom on weekends.
            var s = Shift(routeID: south.id, date: date)
            s.volunteerID = priya.isAvailable(on: date) ? priya.id : tom.id

            // West Berkeley: Marcus when available, otherwise Elena or Sam.
            var w = Shift(routeID: west.id, date: date)
            w.volunteerID = marcus.isAvailable(on: date) ? marcus.id : (elena.isAvailable(on: date) ? elena.id : sam.id)

            switch offset {
            case 1:
                // A volunteer cancelled the day before — the coordinator needs a replacement.
                s.volunteerID = nil
            case 2:
                w.volunteerID = marcus.id
                w.swapRequest = SwapRequest(reason: "Family visiting — could take Thursday instead.",
                                            preferredDate: day(4), requestedAt: ago(days: 1, hour: 18))
                w.claimantID = elena.id
            case 3:
                s.volunteerID = priya.id
                s.swapRequest = SwapRequest(reason: "Doctor's appointment that morning.",
                                            preferredDate: nil, requestedAt: ago(days: 0, hour: 8))
            case 5:
                w.volunteerID = nil
            default: break
            }

            if offset < 0 {
                n.checkedInAt = cal.date(bySettingHour: 9, minute: 35, second: 0, of: date)
                n.completedAt = cal.date(bySettingHour: 11, minute: 50, second: 0, of: date)
                s.checkedInAt = n.checkedInAt
                s.completedAt = cal.date(bySettingHour: 11, minute: 40, second: 0, of: date)
                w.checkedInAt = n.checkedInAt
                w.completedAt = cal.date(bySettingHour: 11, minute: 15, second: 0, of: date)
            }
            if offset == -1 {
                s.feedback = ShiftFeedback(rating: .someIssues,
                                           comment: "Bernice didn't answer and the manager's office was closed. Gloria seemed more tired than usual.",
                                           submittedAt: ago(days: 1, hour: 12))
                n.feedback = ShiftFeedback(rating: .smooth, comment: "Alice's gate code changed — left a note.",
                                           submittedAt: ago(days: 1, hour: 12))
            }
            if offset == 0 {
                // Other volunteers are already out on today's routes.
                s.checkedInAt = cal.date(bySettingHour: 9, minute: 32, second: 0, of: date)
            }
            shifts += [n, s, w]
        }

        // MARK: Reports (past deliveries)
        func shift(_ route: Route, _ offset: Int) -> Shift {
            shifts.first { $0.routeID == route.id && cal.isDate($0.date, inSameDayAs: day(offset)) }!
        }
        func at(_ offset: Int, _ hour: Int, _ minute: Int) -> Date {
            let start = cal.date(bySettingHour: hour, minute: 0, second: 0, of: day(offset))!
            return start.addingTimeInterval(TimeInterval(minute * 60))
        }

        var reports: [DeliveryReport] = []
        for offset in -3...(-1) {
            for route in routes {
                let sh = shift(route, offset)
                for (i, rid) in route.stopIDs.enumerated() {
                    var outcome: DeliveryOutcome = i % 2 == 0 ? .handedToRecipient : .leftAtDropOff
                    var note = ""
                    var resolvedAt: Date?
                    var resolution: String?
                    if offset == -1 && rid == bernice.id {
                        outcome = .noAnswer
                        note = "Knocked twice and called. Manager's office was closed so I couldn't check with them. Kept the meal."
                    }
                    if offset == -1 && rid == gloria.id {
                        outcome = .wellnessConcern
                        note = "Took the meal but seemed more tired than usual and said she hasn't been eating much."
                    }
                    if offset == -2 && rid == frank.id {
                        outcome = .couldNotAccess
                        note = "Building code on the sheet didn't work."
                        resolvedAt = ago(days: 2)
                        resolution = "Called building management — new code is 7731#. Updated the record."
                    }
                    reports.append(DeliveryReport(
                        shiftID: sh.id, recipientID: rid, volunteerID: sh.volunteerID ?? jordan.id,
                        outcome: outcome, note: note, timestamp: at(offset, 10, 5 + i * 14),
                        needsFollowUp: outcome.needsFollowUp, resolvedAt: resolvedAt, resolution: resolution))
                }
            }
        }

        return SampleData(people: [dana, jordan, sam, priya, marcus, elena, tom],
                          recipients: recipients, routes: routes, shifts: shifts, reports: reports)
    }
}

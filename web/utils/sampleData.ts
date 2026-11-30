// Fictional demo data — a port of ios/MealsHelper/Models/SampleData.swift. Names, phone
// numbers (555) and recipients are made up; the situations come from the interview findings
// (locked lobbies, undated conflicting notes, keys thrown from a window, cancelled shifts, etc.).
import type {
  DeliveryOutcome, DeliveryReport, InstructionKind, InstructionNote, NoteSource, Person, Recipient, Route, Shift,
} from './models'
import { isAvailableOn, newID, outcomeNeedsFollowUp, week } from './models'
import { addDays, atTime, isSameDay, startOfDay } from './dates'

export const DEMO = {
  coordinatorEmail: 'dana@demo.org',
  volunteerEmail: 'jordan@demo.org',
  /** Password of the demo sign-ins created by supabase/migrations/*_demo_accounts.sql. */
  password: 'mealsdemo',
} as const

export interface SampleData {
  people: Person[]
  recipients: Recipient[]
  routes: Route[]
  shifts: Shift[]
  reports: DeliveryReport[]
}

/** @param existingIDs profile ids already in the database, by email, so demo people line up with existing accounts. */
export function makeSampleData(now = new Date(), existingIDs: Record<string, string> = {}): SampleData {
  const idFor = (email: string) => existingIDs[email] ?? newID()
  const today = startOfDay(now)
  const day = (offset: number) => addDays(today, offset)
  const ago = (days: number, hour = 15) => atTime(day(-days), hour, 10)

  const person = (name: string, email: string, phone: string, role: Person['role'], available: number[] = [], availabilityNote = '', dayNotes: Record<number, string> = {}): Person => ({
    id: idFor(email), userID: null, name, email, phone, role, availabilityNote,
    availability: week(available).map((d) => ({ ...d, note: dayNotes[d.weekday] ?? '' })),
  })

  // MARK: People
  const dana = person('Dana Reyes', DEMO.coordinatorEmail, '(510) 555-0142', 'coordinator')
  const jordan = person('Jordan Lee', DEMO.volunteerEmail, '(510) 555-0118', 'volunteer', [2, 4, 6, 7], 'Prefers North Berkeley routes.', { 7: 'Before noon' })
  const sam = person('Sam Patel', 'sam@demo.org', '(510) 555-0163', 'volunteer', [3, 5, 7])
  const priya = person('Priya Nair', 'priya@demo.org', '(510) 555-0177', 'volunteer', [2, 3, 4, 5, 6], 'Away Dec 20 – Jan 3.')
  const marcus = person('Marcus Chen', 'marcus@demo.org', '(510) 555-0109', 'volunteer', [2, 3, 4])
  const elena = person('Elena García', 'elena@demo.org', '(510) 555-0185', 'volunteer', [3, 4, 5, 6], 'Delivers by bike — shorter routes work best.', { 6: 'After 10:30' })
  const tom = person('Tom Becker', 'tom@demo.org', '(510) 555-0131', 'volunteer', [1, 2, 7])

  // MARK: Recipients
  const note = (kind: InstructionKind, text: string, o: Partial<InstructionNote> & { status: InstructionNote['status']; source: NoteSource; author: string }): InstructionNote => ({
    id: newID(), kind, text, createdAt: null, confirmedBy: null, confirmedAt: null, originalText: null, ...o,
  })
  const confirmed = (kind: InstructionKind, text: string, daysAgo: number, source: NoteSource = 'coordinator') =>
    note(kind, text, { status: 'confirmed', source, author: dana.name, createdAt: ago(daysAgo), confirmedBy: dana.name, confirmedAt: ago(daysAgo) })

  const recipient = (r: Omit<Recipient, 'id' | 'unit' | 'mealCount' | 'dietaryNotes' | 'accessibilityNotes'> & Partial<Recipient>): Recipient => ({
    id: newID(), unit: null, mealCount: 1, dietaryNotes: [], accessibilityNotes: [], ...r,
  })

  const margaret = recipient({
    firstName: 'Margaret', lastInitial: 'H', address: '1520 Walnut St', latitude: 37.879, longitude: -122.2672,
    phone: '(510) 555-0201', emergencyContact: 'Daughter · (510) 555-0291', mealType: 'With milk',
    dietaryNotes: ['Diabetic-friendly meal'], accessibilityNotes: ['Hard of hearing'],
    notes: [
      confirmed('entry', 'Front gate latch sticks — lift it, then push.', 40),
      confirmed('dropOff', 'Hand the meal to Margaret at the front door.', 40),
      confirmed('communication', 'Knock firmly and wait a full minute. Speak clearly and face her.', 12),
    ],
  })
  const harold = recipient({
    firstName: 'Harold', lastInitial: 'K', address: '2025 Vine St', unit: 'Apt 2B', latitude: 37.8808, longitude: -122.27,
    phone: '(510) 555-0202', emergencyContact: 'Son · (510) 555-0292', mealType: 'Without milk',
    dietaryNotes: ['Low sodium'], accessibilityNotes: ['Limited mobility — may take a few minutes to reach the door'],
    notes: [
      confirmed('entry', "Lobby door is locked. Press buzzer 2B; if he doesn't answer, call Harold and he'll buzz you in.", 6),
      confirmed('dropOff', 'Second floor, left of the stairs. Place the meal on the small table just inside his door — bending down is hard for him.', 6),
    ],
  })
  const rosa = recipient({
    firstName: 'Rosa', lastInitial: 'M', address: '1600 Shattuck Ave', unit: 'Apt 3', latitude: 37.8775, longitude: -122.269,
    phone: '(510) 555-0203', emergencyContact: 'Neighbor · (510) 555-0293', mealType: 'With milk',
    notes: [
      note('entry', 'Use the front entrance.', { status: 'confirmed', source: 'routeSheet', author: 'Route sheet' }),
      note('entry', 'Side door — front is locked now.', { status: 'pending', source: 'handwritten', author: 'Unknown' }),
      note('dropOff', 'Leave at apartment door.', { status: 'confirmed', source: 'routeSheet', author: 'Route sheet' }),
    ],
  })
  const walter = recipient({
    firstName: 'Walter', lastInitial: 'B', address: '1712 Cedar St', unit: 'Unit 3', latitude: 37.877, longitude: -122.266,
    phone: '(510) 555-0204', emergencyContact: 'Caregiver · (510) 555-0294', mealType: 'Without milk',
    dietaryNotes: ['Vegetarian'],
    notes: [
      confirmed('entry', 'Ring unit 3 and step back from the door — Walter drops the lobby key from the third-floor window.', 21),
      confirmed('dropOff', 'Leave the meal outside unit 3 and return the key through the lobby mail slot.', 21),
    ],
  })
  const alice = recipient({
    firstName: 'Alice', lastInitial: 'T', address: '1820 Spruce St', latitude: 37.883, longitude: -122.2715,
    phone: '(510) 555-0205', emergencyContact: 'Daughter · (510) 555-0295', mealType: 'With milk',
    dietaryNotes: ['No shellfish'],
    notes: [
      confirmed('entry', 'Side gate on the left. Keypad code 2290.', 30),
      note('entry', "Gate code changed — keypad wouldn't take 2290. Alice said the new code is 4417.", { status: 'pending', source: 'volunteer', author: sam.name, createdAt: ago(1, 11) }),
      confirmed('dropOff', 'Hand to Alice at the back door.', 30),
      confirmed('noAnswer', 'If no answer, her daughter asked that the meal go in the blue cooler on the porch. Record it in the app.', 9),
    ],
  })
  const james = recipient({
    firstName: 'James', lastInitial: 'W', address: '2930 Ellis St', latitude: 37.856, longitude: -122.265,
    phone: '(510) 555-0206', emergencyContact: 'Sister · (510) 555-0296', mealType: 'Without milk',
    notes: [
      confirmed('entry', 'Friendly dog behind the side gate — use the front walkway only.', 50),
      confirmed('dropOff', 'Hand to James. He usually waits on the porch around 10:30.', 50),
    ],
  })
  const bernice = recipient({
    firstName: 'Bernice', lastInitial: 'O', address: '3015 Adeline St', unit: 'Unit 412', latitude: 37.8545, longitude: -122.27,
    phone: '(510) 555-0207', emergencyContact: 'Case manager · (510) 555-0297', mealType: 'With milk',
    dietaryNotes: ['Soft foods'], accessibilityNotes: ['Uses a walker'],
    notes: [
      confirmed('entry', "Check in at the manager's office on the ground floor. They badge you to the elevator. Several clients live here.", 15),
      confirmed('dropOff', "Knock and hand to Bernice — don't leave the meal in the hallway.", 15),
    ],
  })
  const leon = recipient({
    firstName: 'Leon', lastInitial: 'F', address: '3015 Adeline St', unit: 'Unit 208', latitude: 37.8547, longitude: -122.2702,
    phone: '(510) 555-0208', emergencyContact: 'Daughter · (510) 555-0298', mealType: 'Without milk',
    notes: [
      confirmed('entry', "Same building as Bernice — the manager's office badges you up.", 15),
      confirmed('dropOff', 'Leave on the chair beside his door if he says so through the door.', 15),
    ],
  })
  const gloria = recipient({
    firstName: 'Gloria', lastInitial: 'S', address: '1730 Alcatraz Ave', latitude: 37.8505, longitude: -122.264,
    phone: '(510) 555-0209', emergencyContact: 'Son · (510) 555-0299', mealType: 'With milk',
    dietaryNotes: ['Low sodium'],
    notes: [
      confirmed('dropOff', 'Hand to Gloria at the front door.', 60),
      confirmed('communication', 'Speaks Spanish. A simple “Buenos días, aquí está su comida” works well.', 60),
    ],
  })
  const frank = recipient({
    firstName: 'Frank', lastInitial: 'D', address: '1015 Allston Way', unit: 'Apt 5', latitude: 37.868, longitude: -122.293,
    phone: '(510) 555-0210', emergencyContact: 'Friend · (510) 555-0300', mealType: 'Without milk',
    notes: [
      confirmed('entry', "Building code 7731#. Updated after a volunteer couldn't get in.", 2),
      confirmed('dropOff', 'Leave at apartment door and knock twice.', 45),
    ],
  })
  const mei = recipient({
    firstName: 'Mei', lastInitial: 'L', address: '1240 Addison St', latitude: 37.871, longitude: -122.288,
    phone: '(510) 555-0211', emergencyContact: 'Grandson · (510) 555-0301', mealType: 'With milk',
    dietaryNotes: ['Vegetarian', 'No peanuts'],
    notes: [
      confirmed('communication', 'Call her about 5 minutes before you arrive so she can get to the door.', 20),
      confirmed('dropOff', 'Hand to Mei at the door.', 20),
    ],
  })
  const ruth = recipient({
    firstName: 'Ruth', lastInitial: 'A', address: '1900 Fifth St', latitude: 37.865, longitude: -122.3,
    phone: '(510) 555-0212', emergencyContact: 'Niece · (510) 555-0302', mealType: 'Without milk',
    accessibilityNotes: ['Wheelchair user'],
    notes: [confirmed('entry', 'Use the ramp on the right side of the building.', 33)],
  })

  const recipients = [margaret, harold, rosa, walter, alice, james, bernice, leon, gloria, frank, mei, ruth]

  // MARK: Routes
  const route = (number: number, area: string, stops: Recipient[], estimatedMinutes: number): Route =>
    ({ id: newID(), number, area, stopIDs: stops.map((r) => r.id), estimatedMinutes })
  const north = route(4, 'North Berkeley', [margaret, harold, rosa, walter, alice], 75)
  const south = route(7, 'South Berkeley', [james, bernice, leon, gloria], 65)
  const west = route(2, 'West Berkeley', [frank, mei, ruth], 50)
  const routes = [north, south, west]

  // MARK: Shifts
  const shift = (routeID: string, date: Date): Shift => ({
    id: newID(), routeID, date, volunteerID: null, swapRequest: null, claimantID: null,
    checkedInAt: null, completedAt: null, feedback: null,
  })

  const shifts: Shift[] = []
  for (let offset = -3; offset <= 13; offset++) {
    const date = day(offset)

    // North Berkeley: Jordan when available (always today for the demo), otherwise Sam or Tom.
    const n = shift(north.id, date)
    if (offset === 0 || isAvailableOn(jordan, date)) n.volunteerID = jordan.id
    else if (isAvailableOn(sam, date)) n.volunteerID = sam.id
    else n.volunteerID = tom.id

    // South Berkeley: Priya on weekdays, Tom on weekends.
    const s = shift(south.id, date)
    s.volunteerID = isAvailableOn(priya, date) ? priya.id : tom.id

    // West Berkeley: Marcus when available, otherwise Elena or Sam.
    const w = shift(west.id, date)
    w.volunteerID = isAvailableOn(marcus, date) ? marcus.id : isAvailableOn(elena, date) ? elena.id : sam.id

    switch (offset) {
      case 1:
        // A volunteer cancelled the day before — the coordinator needs a replacement.
        s.volunteerID = null
        break
      case 2:
        w.volunteerID = marcus.id
        w.swapRequest = { reason: 'Family visiting — could take Thursday instead.', preferredDate: day(4), requestedAt: ago(1, 18) }
        w.claimantID = elena.id
        break
      case 3:
        s.volunteerID = priya.id
        s.swapRequest = { reason: "Doctor's appointment that morning.", preferredDate: null, requestedAt: ago(0, 8) }
        break
      case 5:
        w.volunteerID = null
        break
    }

    if (offset < 0) {
      n.checkedInAt = atTime(date, 9, 35)
      n.completedAt = atTime(date, 11, 50)
      s.checkedInAt = n.checkedInAt
      s.completedAt = atTime(date, 11, 40)
      w.checkedInAt = n.checkedInAt
      w.completedAt = atTime(date, 11, 15)
    }
    if (offset === -1) {
      s.feedback = { rating: 'someIssues', comment: "Bernice didn't answer and the manager's office was closed. Gloria seemed more tired than usual.", submittedAt: ago(1, 12) }
      n.feedback = { rating: 'smooth', comment: "Alice's gate code changed — left a note.", submittedAt: ago(1, 12) }
    }
    if (offset === 0) {
      // Other volunteers are already out on today's routes.
      s.checkedInAt = atTime(date, 9, 32)
    }
    shifts.push(n, s, w)
  }

  // MARK: Reports (past deliveries)
  const shiftOn = (r: Route, offset: number) => shifts.find((s) => s.routeID === r.id && isSameDay(s.date, day(offset)))!
  const at = (offset: number, hour: number, minute: number) => new Date(atTime(day(offset), hour).getTime() + minute * 60_000)

  const reports: DeliveryReport[] = []
  for (let offset = -3; offset <= -1; offset++) {
    for (const r of routes) {
      const sh = shiftOn(r, offset)
      r.stopIDs.forEach((rid, i) => {
        let outcome: DeliveryOutcome = i % 2 === 0 ? 'handedToRecipient' : 'leftAtDropOff'
        let note = ''
        let resolvedAt: Date | null = null
        let resolution: string | null = null
        if (offset === -1 && rid === bernice.id) {
          outcome = 'noAnswer'
          note = "Knocked twice and called. Manager's office was closed so I couldn't check with them. Kept the meal."
        }
        if (offset === -1 && rid === gloria.id) {
          outcome = 'wellnessConcern'
          note = "Took the meal but seemed more tired than usual and said she hasn't been eating much."
        }
        if (offset === -2 && rid === frank.id) {
          outcome = 'couldNotAccess'
          note = "Building code on the sheet didn't work."
          resolvedAt = ago(2)
          resolution = 'Called building management — new code is 7731#. Updated the record.'
        }
        reports.push({
          id: newID(), shiftID: sh.id, recipientID: rid, volunteerID: sh.volunteerID ?? jordan.id,
          outcome, note, timestamp: at(offset, 10, 5 + i * 14),
          needsFollowUp: outcomeNeedsFollowUp(outcome), resolvedAt, resolution,
        })
      })
    }
  }

  return { people: [dana, jordan, sam, priya, marcus, elena, tom], recipients, routes, shifts, reports }
}

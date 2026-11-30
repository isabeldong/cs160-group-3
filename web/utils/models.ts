// Domain model — a port of ios/MealsHelper/Models/Models.swift.
// Field names match the Swift models; utils/rows.ts maps them to database rows.

// MARK: People

export type Role = 'volunteer' | 'coordinator'
export const ROLES: Role[] = ['volunteer', 'coordinator']

export interface DayAvailability {
  /** Calendar weekday: 1 = Sunday … 7 = Saturday (same as Swift's Calendar). */
  weekday: number
  isAvailable: boolean
  note: string
}

export interface Person {
  id: string
  /** The Supabase auth user this profile belongs to (null for people a coordinator added). */
  userID: string | null
  name: string
  email: string
  phone: string
  role: Role
  availability: DayAvailability[]
  availabilityNote: string
}

// MARK: Instructions

export type InstructionKind = 'entry' | 'dropOff' | 'communication' | 'noAnswer'
export const INSTRUCTION_KINDS: InstructionKind[] = ['entry', 'dropOff', 'communication', 'noAnswer']

export type NoteStatus = 'confirmed' | 'pending' | 'superseded'
export type NoteSource = 'coordinator' | 'volunteer' | 'routeSheet' | 'handwritten' | 'aiDraft'

export interface InstructionNote {
  id: string
  kind: InstructionKind
  text: string
  status: NoteStatus
  source: NoteSource
  author: string
  /** null means the note was never dated (common with paper route sheets). */
  createdAt: Date | null
  confirmedBy: string | null
  confirmedAt: Date | null
  /** The raw transcript or rough note an AI draft came from, kept for reference. */
  originalText: string | null
}

/** What a volunteer should see for one kind of instruction. */
export type InstructionState =
  | { type: 'confirmed'; note: InstructionNote }
  | { type: 'unconfirmed'; note: InstructionNote }
  | { type: 'conflict'; notes: InstructionNote[] }
  | { type: 'missing' }

export const stateNeedsReview = (s: InstructionState) => s.type === 'conflict' || s.type === 'unconfirmed'

// MARK: Recipients & routes

export type MealType = 'With milk' | 'Without milk'

export interface Recipient {
  id: string
  firstName: string
  lastInitial: string
  address: string
  unit: string | null
  latitude: number
  longitude: number
  phone: string
  emergencyContact: string
  mealType: MealType
  mealCount: number
  dietaryNotes: string[]
  accessibilityNotes: string[]
  notes: InstructionNote[]
}

export const displayName = (r: Recipient) => `${r.firstName} ${r.lastInitial}.`
export const fullAddress = (r: Recipient) => (r.unit ? `${r.address}, ${r.unit}` : r.address)

export const activeNotes = (r: Recipient, kind: InstructionKind) =>
  r.notes.filter((n) => n.kind === kind && n.status !== 'superseded')

export function instructionState(r: Recipient, kind: InstructionKind): InstructionState {
  const active = activeNotes(r, kind)
  if (active.length === 0) return { type: 'missing' }
  if (active.length === 1) {
    const note = active[0]!
    return note.status === 'confirmed' ? { type: 'confirmed', note } : { type: 'unconfirmed', note }
  }
  return { type: 'conflict', notes: active }
}

export const needsReview = (r: Recipient) => INSTRUCTION_KINDS.some((k) => stateNeedsReview(instructionState(r, k)))

/** One-line summary for lists: the confirmed entry instruction, else drop-off. */
export function headline(r: Recipient): string | null {
  for (const kind of ['entry', 'dropOff'] as const) {
    const s = instructionState(r, kind)
    if (s.type === 'confirmed') return s.note.text
  }
  return null
}

export interface Route {
  id: string
  number: number
  area: string
  stopIDs: string[]
  estimatedMinutes: number
}

export const routeName = (r: Route) => `Route ${r.number}`
export const routeTitle = (r: Route) => `Route ${r.number} · ${r.area}`

// MARK: Shifts

export interface SwapRequest {
  reason: string
  preferredDate: Date | null
  requestedAt: Date
}

export type FeedbackRating = 'smooth' | 'someIssues' | 'difficult'
export const FEEDBACK_RATINGS: FeedbackRating[] = ['smooth', 'someIssues', 'difficult']

export interface ShiftFeedback {
  rating: FeedbackRating
  comment: string
  submittedAt: Date
}

export type Coverage = 'covered' | 'swapRequested' | 'awaitingApproval' | 'open'

export interface Shift {
  id: string
  routeID: string
  /** Start of the delivery day. */
  date: Date
  volunteerID: string | null
  swapRequest: SwapRequest | null
  /** A volunteer who offered to take this shift; the coordinator confirms. */
  claimantID: string | null
  checkedInAt: Date | null
  completedAt: Date | null
  feedback: ShiftFeedback | null
}

export function coverage(s: Shift): Coverage {
  if (s.claimantID) return 'awaitingApproval'
  if (!s.volunteerID) return 'open'
  if (s.swapRequest) return 'swapRequested'
  return 'covered'
}

// MARK: Deliveries

export type DeliveryOutcome = 'handedToRecipient' | 'leftAtDropOff' | 'noAnswer' | 'couldNotAccess' | 'wellnessConcern' | 'other'

export const DELIVERED_OUTCOMES: DeliveryOutcome[] = ['handedToRecipient', 'leftAtDropOff']
export const PROBLEM_OUTCOMES: DeliveryOutcome[] = ['noAnswer', 'couldNotAccess', 'wellnessConcern', 'other']

export const isDelivered = (o: DeliveryOutcome) =>
  o === 'handedToRecipient' || o === 'leftAtDropOff' || o === 'wellnessConcern'
export const outcomeNeedsFollowUp = (o: DeliveryOutcome) => !DELIVERED_OUTCOMES.includes(o)

/** Program guidance shown right after the volunteer picks this outcome. */
export function outcomeNextStep(o: DeliveryOutcome): string | null {
  switch (o) {
    case 'noAnswer':
    case 'couldNotAccess':
      return 'Keep the meal with you and continue your route. The coordinator will follow up, and this stop will stay on your list to come back to.'
    case 'wellnessConcern':
      return 'If anyone needs urgent help, call 911 first. Then let the coordinator know what you saw.'
    default:
      return null
  }
}

export interface DeliveryReport {
  id: string
  shiftID: string
  recipientID: string
  volunteerID: string | null
  outcome: DeliveryOutcome
  note: string
  timestamp: Date
  needsFollowUp: boolean
  resolvedAt: Date | null
  resolution: string | null
}

export const isOpenIssue = (r: DeliveryReport) => r.needsFollowUp && !r.resolvedAt

// MARK: Person helpers

const WEEKDAY_NAMES = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday']
export const weekdayName = (weekday: number) => WEEKDAY_NAMES[weekday - 1]!
export const weekdayShort = (weekday: number) => weekdayName(weekday).slice(0, 3)
/** Monday-first ordering for display. */
export const displayOrder = (weekday: number) => (weekday + 5) % 7

export function week(available: number[] = []): DayAvailability[] {
  return [1, 2, 3, 4, 5, 6, 7]
    .map((weekday) => ({ weekday, isAvailable: available.includes(weekday), note: '' }))
    .sort((a, b) => displayOrder(a.weekday) - displayOrder(b.weekday))
}

export const firstName = (name: string) => name.split(' ').filter(Boolean)[0] ?? name

export function shortName(name: string) {
  const parts = name.split(' ').filter(Boolean)
  if (parts.length < 2) return name
  return `${parts[0]} ${parts[parts.length - 1]![0]}.`
}

export const initials = (name: string) =>
  name.split(' ').filter(Boolean).slice(0, 2).map((p) => p[0]).join('')

/** 1 = Sunday … 7 = Saturday. */
export const weekdayOf = (date: Date) => date.getDay() + 1

export const isAvailableOn = (p: Person, date: Date) =>
  p.availability.find((d) => d.weekday === weekdayOf(date))?.isAvailable ?? false

export function availabilityNoteOn(p: Person, date: Date): string | null {
  const note = p.availability.find((d) => d.weekday === weekdayOf(date))?.note ?? ''
  return note || null
}

// MARK: Program-wide guidance

export const Program = {
  name: 'East Bay Meals on Wheels',
  pickupSite: 'North Berkeley pickup site',
  pickupTime: '9:30 AM',
  deliveryWindow: '10 AM – 1 PM',
  noAnswerSteps: [
    'Knock, then call the recipient once.',
    'Still no answer? Call the coordinator.',
    'Keep the meal with you and continue your route. The office will follow up.',
  ],
} as const

export const newID = () => crypto.randomUUID()

import { formatPhone } from './links'
// Database row shapes (snake_case, matching supabase/migrations) and their mapping to the
// app models — a port of the Rows enum in ios/MealsHelper/Services/SupabaseService.swift.
// Dates are written as ISO-8601 strings, which the Swift client also reads and writes,
// so both apps can share one database.
import type {
  DayAvailability, DeliveryOutcome, DeliveryReport, FeedbackRating, InstructionKind, InstructionNote,
  MealType, NoteSource, NoteStatus, Person, Recipient, Role, Route, Shift, ShiftFeedback, SwapRequest,
} from './models'
import { INSTRUCTION_KINDS, week } from './models'

type ISO = string

export interface ProfileRow {
  id: string
  user_id: string | null
  name: string
  email: string
  phone: string
  role: string
  availability: DayAvailability[]
  availability_note: string
}

export interface RecipientRow {
  id: string
  first_name: string
  last_initial: string
  address: string
  unit: string | null
  latitude: number
  longitude: number
  phone: string
  emergency_contact: string
  meal_type: string
  meal_count: number
  dietary_notes: string[]
  accessibility_notes: string[]
}

export interface NoteRow {
  id: string
  recipient_id: string
  kind: string
  text: string
  status: string
  source: string
  author: string
  created_at: ISO | null
  confirmed_by: string | null
  confirmed_at: ISO | null
  original_text: string | null
}

export interface RouteRow {
  id: string
  number: number
  area: string
  stop_ids: string[]
  estimated_minutes: number
}

interface SwapJSON { reason: string; preferredDate: ISO | null; requestedAt: ISO }
interface FeedbackJSON { rating: string; comment: string; submittedAt: ISO }

export interface ShiftRow {
  id: string
  route_id: string
  date: ISO
  volunteer_id: string | null
  swap_request: SwapJSON | null
  claimant_id: string | null
  checked_in_at: ISO | null
  completed_at: ISO | null
  feedback: FeedbackJSON | null
}

export interface ReportRow {
  id: string
  shift_id: string
  recipient_id: string
  volunteer_id: string | null
  outcome: string
  note: string
  timestamp: ISO
  needs_follow_up: boolean
  resolved_at: ISO | null
  resolution: string | null
}

const date = (s: ISO | null | undefined) => (s ? new Date(s) : null)
export const iso = (d: Date | null | undefined) => (d ? d.toISOString() : null)

// MARK: Profiles

export function personFromRow(row: ProfileRow): Person {
  const days = week()
  for (const day of row.availability ?? []) {
    const i = days.findIndex((d) => d.weekday === day.weekday)
    if (i >= 0) days[i] = { weekday: day.weekday, isAvailable: !!day.isAvailable, note: day.note ?? '' }
  }
  return {
    id: row.id, userID: row.user_id, name: row.name, email: row.email, phone: formatPhone(row.phone),
    role: (row.role === 'coordinator' ? 'coordinator' : 'volunteer') as Role,
    availability: days, availabilityNote: row.availability_note ?? '',
  }
}

/** Profile fields a write may set — never user_id, which only the sign-up trigger links. */
export const personWrite = (p: Person) => ({
  id: p.id, name: p.name, email: p.email.toLowerCase(), phone: p.phone, role: p.role,
  availability: p.availability, availability_note: p.availabilityNote,
})

// MARK: Recipients & notes

export function recipientFromRow(row: RecipientRow, notes: InstructionNote[]): Recipient {
  return {
    id: row.id, firstName: row.first_name, lastInitial: row.last_initial, address: row.address, unit: row.unit,
    latitude: row.latitude, longitude: row.longitude, phone: row.phone, emergencyContact: row.emergency_contact,
    mealType: (row.meal_type === 'Without milk' ? 'Without milk' : 'With milk') as MealType,
    mealCount: row.meal_count, dietaryNotes: row.dietary_notes ?? [], accessibilityNotes: row.accessibility_notes ?? [],
    notes,
  }
}

export const recipientRow = (r: Recipient): RecipientRow => ({
  id: r.id, first_name: r.firstName, last_initial: r.lastInitial, address: r.address, unit: r.unit,
  latitude: r.latitude, longitude: r.longitude, phone: r.phone, emergency_contact: r.emergencyContact,
  meal_type: r.mealType, meal_count: r.mealCount, dietary_notes: r.dietaryNotes, accessibility_notes: r.accessibilityNotes,
})

const STATUSES: NoteStatus[] = ['confirmed', 'pending', 'superseded']
const SOURCES: NoteSource[] = ['coordinator', 'volunteer', 'routeSheet', 'handwritten', 'aiDraft']

export function noteFromRow(row: NoteRow): InstructionNote | null {
  if (!INSTRUCTION_KINDS.includes(row.kind as InstructionKind)) return null
  if (!STATUSES.includes(row.status as NoteStatus) || !SOURCES.includes(row.source as NoteSource)) return null
  return {
    id: row.id, kind: row.kind as InstructionKind, text: row.text, status: row.status as NoteStatus,
    source: row.source as NoteSource, author: row.author, createdAt: date(row.created_at),
    confirmedBy: row.confirmed_by, confirmedAt: date(row.confirmed_at), originalText: row.original_text,
  }
}

export const noteRow = (n: InstructionNote, recipientID: string): NoteRow => ({
  id: n.id, recipient_id: recipientID, kind: n.kind, text: n.text, status: n.status, source: n.source,
  author: n.author, created_at: iso(n.createdAt), confirmed_by: n.confirmedBy, confirmed_at: iso(n.confirmedAt),
  original_text: n.originalText,
})

// MARK: Routes

export const routeFromRow = (row: RouteRow): Route => ({
  id: row.id, number: row.number, area: row.area, stopIDs: row.stop_ids ?? [], estimatedMinutes: row.estimated_minutes,
})

export const routeRow = (r: Route): RouteRow => ({
  id: r.id, number: r.number, area: r.area, stop_ids: r.stopIDs, estimated_minutes: r.estimatedMinutes,
})

// MARK: Shifts

export const swapJSON = (s: SwapRequest | null): SwapJSON | null =>
  s ? { reason: s.reason, preferredDate: iso(s.preferredDate), requestedAt: s.requestedAt.toISOString() } : null

export const feedbackJSON = (f: ShiftFeedback | null): FeedbackJSON | null =>
  f ? { rating: f.rating, comment: f.comment, submittedAt: f.submittedAt.toISOString() } : null

export function shiftFromRow(row: ShiftRow): Shift {
  const swap = row.swap_request
  const fb = row.feedback
  return {
    id: row.id, routeID: row.route_id, date: new Date(row.date), volunteerID: row.volunteer_id,
    swapRequest: swap ? { reason: swap.reason, preferredDate: date(swap.preferredDate), requestedAt: new Date(swap.requestedAt) } : null,
    claimantID: row.claimant_id, checkedInAt: date(row.checked_in_at), completedAt: date(row.completed_at),
    feedback: fb ? { rating: fb.rating as FeedbackRating, comment: fb.comment ?? '', submittedAt: new Date(fb.submittedAt) } : null,
  }
}

export const shiftRow = (s: Shift): ShiftRow => ({
  id: s.id, route_id: s.routeID, date: s.date.toISOString(), volunteer_id: s.volunteerID,
  swap_request: swapJSON(s.swapRequest), claimant_id: s.claimantID, checked_in_at: iso(s.checkedInAt),
  completed_at: iso(s.completedAt), feedback: feedbackJSON(s.feedback),
})

// MARK: Reports

const OUTCOMES: DeliveryOutcome[] = ['handedToRecipient', 'leftAtDropOff', 'noAnswer', 'couldNotAccess', 'wellnessConcern', 'other']

export function reportFromRow(row: ReportRow): DeliveryReport | null {
  if (!OUTCOMES.includes(row.outcome as DeliveryOutcome)) return null
  return {
    id: row.id, shiftID: row.shift_id, recipientID: row.recipient_id, volunteerID: row.volunteer_id,
    outcome: row.outcome as DeliveryOutcome, note: row.note, timestamp: new Date(row.timestamp),
    needsFollowUp: row.needs_follow_up, resolvedAt: date(row.resolved_at), resolution: row.resolution,
  }
}

export const reportRow = (r: DeliveryReport): ReportRow => ({
  id: r.id, shift_id: r.shiftID, recipient_id: r.recipientID, volunteer_id: r.volunteerID, outcome: r.outcome,
  note: r.note, timestamp: r.timestamp.toISOString(), needs_follow_up: r.needsFollowUp,
  resolved_at: iso(r.resolvedAt), resolution: r.resolution,
})

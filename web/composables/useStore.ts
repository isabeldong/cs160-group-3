// The shared record, backed by Supabase — a port of ios/MealsHelper/Store/AppStore.swift.
// Volunteers and coordinators read the same recipients, so a change the coordinator
// confirms reaches whoever delivers next — live, via Realtime.
//
// Mutations update local state immediately (so the UI stays snappy with a bag in one
// hand), then write to Supabase. If a write fails, the error is shown and the data is
// reloaded from the server.
import { reactive } from 'vue'
import type { RealtimeChannel } from '@supabase/supabase-js'
import type {
  DayAvailability, DeliveryReport, InstructionKind, InstructionNote, NoteSource, Person, Recipient, Route, Shift,
  ShiftFeedback,
} from '~/utils/models'
import { coverage, displayName, isDelivered, isOpenIssue, needsReview, newID } from '~/utils/models'
import { kindInfo } from '~/utils/labels'
import {
  feedbackJSON, iso, noteFromRow, noteRow, personFromRow, personWrite, recipientFromRow, recipientRow,
  reportFromRow, reportRow, routeFromRow, routeRow, shiftFromRow, shiftRow, swapJSON,
  type NoteRow, type ProfileRow, type RecipientRow, type ReportRow, type RouteRow, type ShiftRow,
} from '~/utils/rows'
import { addDays, isPast, isSameDay, isToday, startOfDay, weekInterval } from '~/utils/dates'
import { friendlyMessage } from '~/utils/errors'
import { makeSampleData } from '~/utils/sampleData'

export type Phase = 'starting' | 'signedOut' | 'loading' | 'ready'

/** supabase-js returns errors instead of throwing; this throws them. */
async function must<T extends { error: unknown }>(request: PromiseLike<T>): Promise<T> {
  const result = await request
  if (result.error) throw result.error
  return result
}

// Non-reactive session plumbing.
let started = false
let authUserID: string | null = null
let channel: RealtimeChannel | null = null
let pendingReload: ReturnType<typeof setTimeout> | null = null

class AppStore {
  phase: Phase = 'starting'
  people: Person[] = []
  recipients: Recipient[] = []
  routes: Route[] = []
  shifts: Shift[] = []
  reports: DeliveryReport[] = []
  currentUserID: string | null = null
  errorMessage: string | null = null
  isWorking = false
  /** Writes still on their way to the server (P2: "edits sometimes didn't save"). */
  pendingSaves = 0
  lastSavedAt: Date | null = null
  /** Set when a write fails; cleared by the next successful one. */
  saveFailure: string | null = null
  /** Delivery problems that arrived since the coordinator opened the app, waiting to be announced. */
  incomingIssues: DeliveryReport[] = []

  // MARK: Session lifecycle

  /** Follows the auth session for the app's lifetime. Called once from plugins/store.client.ts. */
  start() {
    if (started) return
    started = true
    const supabase = useSupabase()
    supabase.auth.onAuthStateChange((event, session) => {
      // Don't call Supabase inside this callback (it can deadlock the auth lock); defer.
      setTimeout(() => {
        if (session && event !== 'SIGNED_OUT') {
          if (authUserID !== session.user.id) {
            authUserID = session.user.id
            void this.enterSession()
          }
        } else if (event === 'INITIAL_SESSION' || event === 'SIGNED_OUT') {
          void this.leaveSession()
        }
      }, 0)
    })
  }

  private async enterSession() {
    this.phase = 'loading'
    await this.reload()
    this.subscribeToChanges()
    this.phase = 'ready'
  }

  private async leaveSession() {
    if (channel) await useSupabase().removeChannel(channel)
    channel = null
    authUserID = null
    this.currentUserID = null
    this.people = []; this.recipients = []; this.routes = []; this.shifts = []; this.reports = []
    this.phase = 'signedOut'
  }

  /** Fetches everything this user is allowed to see (row-level security decides what that is). */
  async reload() {
    const supabase = useSupabase()
    const known = new Set(this.reports.map((x) => x.id))
    const announce = this.phase === 'ready' && !this.isWorking
    try {
      const [p, r, n, ro, s, re] = await Promise.all([
        must(supabase.from('profiles').select()),
        must(supabase.from('recipients').select()),
        must(supabase.from('instruction_notes').select()),
        must(supabase.from('routes').select().order('number')),
        must(supabase.from('shifts').select().order('date')),
        must(supabase.from('delivery_reports').select()),
      ])
      const notesByRecipient = new Map<string, InstructionNote[]>()
      for (const row of (n.data ?? []) as NoteRow[]) {
        const note = noteFromRow(row)
        if (!note) continue
        const list = notesByRecipient.get(row.recipient_id) ?? []
        list.push(note)
        notesByRecipient.set(row.recipient_id, list)
      }
      this.people = ((p.data ?? []) as ProfileRow[]).map(personFromRow)
      this.recipients = ((r.data ?? []) as RecipientRow[]).map((row) => recipientFromRow(row, notesByRecipient.get(row.id) ?? []))
      this.routes = ((ro.data ?? []) as RouteRow[]).map(routeFromRow)
      this.shifts = ((s.data ?? []) as ShiftRow[]).map(shiftFromRow)
      this.reports = ((re.data ?? []) as ReportRow[]).map(reportFromRow).filter((x): x is DeliveryReport => !!x)
      this.currentUserID = this.people.find((x) => x.userID && x.userID === authUserID)?.id ?? null
      if (announce && this.isCoordinator) {
        this.incomingIssues.push(...this.reports.filter((x) => !known.has(x.id) && isOpenIssue(x)))
      }
    } catch (error) {
      this.show(error)
    }
  }

  private subscribeToChanges() {
    if (channel) return
    // Realtime is a nice-to-have; manual refresh still works if it can't connect.
    channel = useSupabase()
      .channel('meals-helper')
      .on('postgres_changes', { event: '*', schema: 'public' }, () => this.scheduleReload())
      .subscribe()
  }

  /** Coalesces bursts of change events (e.g. a demo reset) into one reload. */
  private scheduleReload() {
    if (pendingReload) clearTimeout(pendingReload)
    pendingReload = setTimeout(() => void this.reload(), 400)
  }

  show(error: unknown) {
    this.errorMessage = friendlyMessage(error)
  }

  /** Runs a server write in the background. On failure, says plainly what was lost and
   *  resyncs, so the screen never shows a change the server doesn't have. */
  private sync(operation: () => Promise<unknown>, what = 'Your last change') {
    this.pendingSaves++
    operation()
      .then(() => {
        this.lastSavedAt = new Date()
        this.saveFailure = null
      })
      .catch(async (error) => {
        const reason = friendlyMessage(error).replace(/\.$/, '')
        this.saveFailure = `${what} didn't save (${reason}). The screen now shows what's on the server, so please make the change again.`
        await this.reload()
      })
      .finally(() => { this.pendingSaves-- })
  }

  // MARK: Auth

  async signIn(email: string, password: string) {
    await must(useSupabase().auth.signInWithPassword({ email: email.trim().toLowerCase(), password }))
  }

  /** Creates the account. Returns true if the user must confirm their email before signing in. */
  async signUp(person: Pick<Person, 'name' | 'email' | 'phone' | 'role' | 'availability' | 'availabilityNote'>, password: string) {
    const { data } = await must(useSupabase().auth.signUp({
      email: person.email.trim().toLowerCase(),
      password,
      options: {
        emailRedirectTo: window.location.origin,
        data: {
          name: person.name, phone: formatPhone(person.phone), role: person.role,
          availability: person.availability, availability_note: person.availabilityNote,
        },
      },
    }))
    return data.session == null
  }

  signOut() {
    void useSupabase().auth.signOut()
  }

  // MARK: Lookups

  get currentUser() { return this.person(this.currentUserID) }
  get isCoordinator() { return this.currentUser?.role === 'coordinator' }
  get coordinator() {
    return this.people.filter((p) => p.role === 'coordinator').sort((a, b) => (a.userID ? 0 : 1) - (b.userID ? 0 : 1))[0] ?? null
  }
  get volunteers() {
    return this.people.filter((p) => p.role === 'volunteer').sort((a, b) => a.name.localeCompare(b.name))
  }

  person(id: string | null | undefined) { return id ? this.people.find((p) => p.id === id) ?? null : null }
  recipient(id: string | null | undefined) { return id ? this.recipients.find((r) => r.id === id) ?? null : null }
  route(id: string | null | undefined) { return id ? this.routes.find((r) => r.id === id) ?? null : null }
  shift(id: string | null | undefined) { return id ? this.shifts.find((s) => s.id === id) ?? null : null }

  stops(route: Route) { return route.stopIDs.map((id) => this.recipient(id)).filter((r): r is Recipient => !!r) }
  routesContaining(recipientID: string) { return this.routes.filter((r) => r.stopIDs.includes(recipientID)) }

  // MARK: Profile

  updateAvailability(personID: string, days: DayAvailability[], note: string) {
    const p = this.person(personID)
    if (!p) return
    p.availability = days
    p.availabilityNote = note
    this.sync(() => must(useSupabase().from('profiles').update({ availability: days, availability_note: note }).eq('id', personID)), 'Your availability')
  }

  // MARK: Shifts (volunteer)

  shiftsFor(personID: string) {
    return this.shifts.filter((s) => s.volunteerID === personID).sort((a, b) => +a.date - +b.date)
  }
  todayShift(personID: string) {
    return this.shifts.find((s) => s.volunteerID === personID && isToday(s.date)) ?? null
  }
  upcomingShiftsFor(personID: string) {
    const today = startOfDay(new Date())
    return this.shiftsFor(personID).filter((s) => s.date >= today)
  }
  /** Shifts another volunteer could pick up: unassigned or offered up for a swap. */
  openShifts(personID: string) {
    return this.shifts
      .filter((s) => !isPast(s.date) && s.volunteerID !== personID && !s.claimantID)
      .filter((s) => ['open', 'swapRequested'].includes(coverage(s)))
      .sort((a, b) => +a.date - +b.date)
  }
  pendingClaims(personID: string) {
    return this.shifts.filter((s) => s.claimantID === personID && !isPast(s.date)).sort((a, b) => +a.date - +b.date)
  }

  private rpc(fn: string, params: Record<string, unknown>, what?: string) {
    this.sync(() => must(useSupabase().rpc(fn, params)), what)
  }

  checkIn(shiftID: string) {
    const s = this.shift(shiftID); if (!s) return
    s.checkedInAt = new Date()
    this.rpc('check_in', { shift_id: shiftID }, 'Your check-in')
  }

  requestSwap(shiftID: string, reason: string, preferredDate: Date | null) {
    const s = this.shift(shiftID); if (!s) return
    s.swapRequest = { reason, preferredDate, requestedAt: new Date() }
    this.rpc('request_swap', { shift_id: shiftID, reason, preferred_date: iso(preferredDate) }, 'Your swap request')
  }

  cancelSwap(shiftID: string) {
    const s = this.shift(shiftID); if (!s) return
    s.swapRequest = null
    s.claimantID = null
    this.rpc('cancel_swap', { shift_id: shiftID })
  }

  claim(shiftID: string, personID: string) {
    const s = this.shift(shiftID); if (!s) return
    s.claimantID = personID
    this.rpc('claim_shift', { shift_id: shiftID }, 'Your offer to take this shift')
  }

  withdrawClaim(shiftID: string) {
    const s = this.shift(shiftID); if (!s) return
    s.claimantID = null
    this.rpc('withdraw_claim', { shift_id: shiftID })
  }

  completeShift(shiftID: string, feedback: ShiftFeedback | null) {
    const s = this.shift(shiftID); if (!s) return
    s.completedAt = new Date()
    s.feedback = feedback
    this.rpc('complete_shift', { shift_id: shiftID, feedback: feedbackJSON(feedback) })
  }

  // MARK: Shifts (coordinator)

  shiftsOn(date: Date) {
    return this.shifts
      .filter((s) => isSameDay(s.date, date))
      .sort((a, b) => (this.route(a.routeID)?.number ?? 0) - (this.route(b.routeID)?.number ?? 0))
  }
  upcomingShifts(days: number) {
    const today = startOfDay(new Date())
    const end = addDays(today, days)
    return this.shifts.filter((s) => s.date >= today && s.date < end).sort((a, b) => +a.date - +b.date)
  }
  shiftsNeedingAttention(days = 7) {
    return this.upcomingShifts(days).filter((s) => coverage(s) !== 'covered')
  }

  private pushCoverage(shiftID: string) {
    const s = this.shift(shiftID); if (!s) return
    const values = { volunteer_id: s.volunteerID, claimant_id: s.claimantID, swap_request: swapJSON(s.swapRequest) }
    this.sync(() => must(useSupabase().from('shifts').update(values).eq('id', shiftID)), 'The coverage change')
  }

  approveClaim(shiftID: string) {
    const s = this.shift(shiftID); if (!s?.claimantID) return
    s.volunteerID = s.claimantID
    s.claimantID = null
    s.swapRequest = null
    this.pushCoverage(shiftID)
  }

  declineClaim(shiftID: string) {
    const s = this.shift(shiftID); if (!s) return
    s.claimantID = null
    this.pushCoverage(shiftID)
  }

  assign(shiftID: string, personID: string | null) {
    const s = this.shift(shiftID); if (!s) return
    s.volunteerID = personID
    s.claimantID = null
    s.swapRequest = null
    this.pushCoverage(shiftID)
  }

  shiftCount(personID: string, inWeekOf: Date) {
    const { start, end } = weekInterval(inWeekOf)
    return this.shifts.filter((s) => s.volunteerID === personID && s.date >= start && s.date < end).length
  }

  // MARK: Deliveries

  reportsForShift(shiftID: string) { return this.reports.filter((r) => r.shiftID === shiftID) }

  latestReport(shiftID: string, recipientID: string): DeliveryReport | null {
    let latest: DeliveryReport | null = null
    for (const r of this.reports) {
      if (r.shiftID === shiftID && r.recipientID === recipientID && (!latest || r.timestamp > latest.timestamp)) latest = r
    }
    return latest
  }

  reportsForRecipient(recipientID: string) {
    return this.reports.filter((r) => r.recipientID === recipientID).sort((a, b) => +b.timestamp - +a.timestamp)
  }

  deliveredCount(shiftID: string) {
    const route = this.route(this.shift(shiftID)?.routeID)
    if (!route) return 0
    return route.stopIDs.filter((id) => { const r = this.latestReport(shiftID, id); return !!r && isDelivered(r.outcome) }).length
  }

  attemptedCount(shiftID: string) {
    const route = this.route(this.shift(shiftID)?.routeID)
    if (!route) return 0
    return route.stopIDs.filter((id) => this.latestReport(shiftID, id)).length
  }

  record(report: DeliveryReport) {
    this.reports.push(report)
    this.sync(() => must(useSupabase().from('delivery_reports').insert(reportRow(report))), 'The delivery report')
  }

  get openIssues() { return this.reports.filter(isOpenIssue).sort((a, b) => +b.timestamp - +a.timestamp) }
  get resolvedIssues() {
    return this.reports.filter((r) => r.needsFollowUp && r.resolvedAt).sort((a, b) => +b.timestamp - +a.timestamp)
  }

  resolve(reportID: string, resolution: string) {
    const r = this.reports.find((x) => x.id === reportID); if (!r) return
    const now = new Date()
    r.resolvedAt = now
    r.resolution = resolution
    this.sync(() => must(useSupabase().from('delivery_reports').update({ resolved_at: now.toISOString(), resolution }).eq('id', reportID)), 'The resolution')
  }

  get recentFeedback() {
    return this.shifts.filter((s) => s.feedback).sort((a, b) => +(b.feedback?.submittedAt ?? 0) - +(a.feedback?.submittedAt ?? 0))
  }

  // MARK: Instructions (shared recipient record)

  get recipientsNeedingReview() { return this.recipients.filter(needsReview) }

  /** A volunteer reports that an instruction looks wrong. It stays pending (and visible next
   *  to the current one) until the coordinator confirms. */
  suggestInstruction(recipientID: string, kind: InstructionKind, text: string, author: string) {
    const r = this.recipient(recipientID); if (!r) return
    const note: InstructionNote = {
      id: newID(), kind, text, status: 'pending', source: 'volunteer', author, createdAt: new Date(),
      confirmedBy: null, confirmedAt: null, originalText: null,
    }
    r.notes.push(note)
    this.sync(() => must(useSupabase().from('instruction_notes').insert(noteRow(note, recipientID))), 'Your suggested update')
  }

  /** Supersedes every other active note of `kind` on the server. */
  private async supersedeOthers(recipientID: string, kind: InstructionKind, keep: string | null) {
    let query = useSupabase().from('instruction_notes').update({ status: 'superseded' })
      .eq('recipient_id', recipientID).eq('kind', kind).neq('status', 'superseded')
    if (keep) query = query.neq('id', keep)
    await must(query)
  }

  /** Coordinator keeps one existing note; every other active note of that kind is superseded. */
  confirm(noteID: string, recipientID: string, by: string) {
    const r = this.recipient(recipientID)
    const kind = r?.notes.find((n) => n.id === noteID)?.kind
    if (!r || !kind) return
    const now = new Date()
    for (const n of r.notes) {
      if (n.kind !== kind || n.status === 'superseded') continue
      if (n.id === noteID) { n.status = 'confirmed'; n.confirmedBy = by; n.confirmedAt = now }
      else n.status = 'superseded'
    }
    this.sync(async () => {
      await this.supersedeOthers(recipientID, kind, noteID)
      await must(useSupabase().from('instruction_notes')
        .update({ status: 'confirmed', confirmed_by: by, confirmed_at: now.toISOString() }).eq('id', noteID))
    }, 'Confirming the instruction')
  }

  /** Coordinator publishes a new confirmed instruction, replacing the current ones of that kind. */
  publish(recipientID: string, kind: InstructionKind, text: string, source: NoteSource, originalText: string | null, by: string) {
    const r = this.recipient(recipientID); if (!r) return
    const now = new Date()
    const note: InstructionNote = {
      id: newID(), kind, text, status: 'confirmed', source, author: by, createdAt: now,
      confirmedBy: by, confirmedAt: now, originalText,
    }
    for (const n of r.notes) if (n.kind === kind && n.status !== 'superseded') n.status = 'superseded'
    r.notes.push(note)
    this.sync(async () => {
      await this.supersedeOthers(recipientID, kind, null)
      await must(useSupabase().from('instruction_notes').insert(noteRow(note, recipientID)))
    }, `The new "${kindInfo[kind].title}" instruction`)
  }

  dismiss(noteID: string, recipientID: string) {
    const n = this.recipient(recipientID)?.notes.find((x) => x.id === noteID)
    if (n) n.status = 'superseded'
    this.sync(() => must(useSupabase().from('instruction_notes').update({ status: 'superseded' }).eq('id', noteID)), 'Dismissing the note')
  }

  updateDetails(recipientID: string, dietary: string[], accessibility: string[]) {
    const r = this.recipient(recipientID); if (!r) return
    r.dietaryNotes = dietary
    r.accessibilityNotes = accessibility
    this.sync(() => must(useSupabase().from('recipients')
      .update({ dietary_notes: dietary, accessibility_notes: accessibility }).eq('id', recipientID)), 'The needs & preferences change')
  }

  /** Contact and meal details a coordinator keeps current (P2 updated route sheets nightly). */
  updateRecipientInfo(recipientID: string, info: Pick<Recipient, 'unit' | 'phone' | 'emergencyContact' | 'mealType' | 'mealCount'>) {
    const r = this.recipient(recipientID); if (!r) return
    Object.assign(r, info)
    this.sync(() => must(useSupabase().from('recipients').update({
      unit: info.unit || null, phone: info.phone, emergency_contact: info.emergencyContact,
      meal_type: info.mealType, meal_count: info.mealCount,
    }).eq('id', recipientID)), `${displayName(r)}'s details`)
  }

  /** The coordinator records a check-in at pickup, e.g. for a volunteer who works from the paper sheet. */
  setCheckedIn(shiftID: string, checkedIn: boolean) {
    const s = this.shift(shiftID); if (!s) return
    s.checkedInAt = checkedIn ? new Date() : null
    this.sync(() => must(useSupabase().from('shifts').update({ checked_in_at: iso(s.checkedInAt) }).eq('id', shiftID)), 'The check-in')
  }

  // MARK: Demo data (coordinators)

  /** Replaces all routes, recipients, shifts and reports with the fictional demo set, dated
   *  relative to today. Demo people are matched to existing profiles by email. */
  async loadDemoData() {
    if (!this.isCoordinator) return
    const supabase = useSupabase()
    this.isWorking = true
    try {
      const none = '00000000-0000-0000-0000-000000000000'
      for (const table of ['delivery_reports', 'shifts', 'routes', 'recipients']) {
        await must(supabase.from(table).delete().neq('id', none))
      }
      const existing: Record<string, string> = {}
      for (const p of this.people) existing[p.email.toLowerCase()] ??= p.id
      const data = makeSampleData(new Date(), existing)

      await must(supabase.from('profiles').upsert(data.people.map(personWrite), { onConflict: 'id' }))
      await must(supabase.from('recipients').insert(data.recipients.map(recipientRow)))
      await must(supabase.from('instruction_notes').insert(data.recipients.flatMap((r) => r.notes.map((n) => noteRow(n, r.id)))))
      await must(supabase.from('routes').insert(data.routes.map(routeRow)))
      await must(supabase.from('shifts').insert(data.shifts.map(shiftRow)))
      await must(supabase.from('delivery_reports').insert(data.reports.map(reportRow)))
    } catch (error) {
      this.show(error)
    }
    await this.reload()
    this.isWorking = false
  }
}

const store = reactive(new AppStore())

/** The app-wide store (always call its methods as `store.method()`, so `this` is the reactive proxy). */
export const useStore = () => store

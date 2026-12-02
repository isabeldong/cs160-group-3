// Display metadata (titles, icons, colors) for the model enums. Icons are Lucide
// stand-ins for the SF Symbols the iOS app uses.
import type { Coverage, DeliveryOutcome, FeedbackRating, InstructionKind, NoteSource, Role } from './models'

/** Theme colors. Components turn a tone into literal Tailwind classes (see utils/tones.ts). */
export type Tone = 'accent' | 'attention' | 'confirmed' | 'danger' | 'pending' | 'muted'

export const roleInfo: Record<Role, { title: string; icon: string; pitch: string }> = {
  volunteer: { title: 'Volunteer', icon: 'i-lucide-car', pitch: "Deliver meals, check each stop's instructions, and swap shifts." },
  coordinator: { title: 'Coordinator', icon: 'i-lucide-clipboard-list', pitch: 'Keep routes covered, confirm instruction changes, and follow up on problems.' },
}

export const kindInfo: Record<InstructionKind, { title: string; icon: string }> = {
  entry: { title: 'How to get in', icon: 'i-lucide-key' },
  dropOff: { title: 'Drop-off', icon: 'i-lucide-shopping-bag' },
  communication: { title: 'At the door', icon: 'i-lucide-door-open' },
  noAnswer: { title: 'If no one answers', icon: 'i-lucide-phone-forwarded' },
}

export const sourceInfo: Record<NoteSource, { label: string; icon: string }> = {
  coordinator: { label: 'Coordinator', icon: 'i-lucide-shield-check' },
  volunteer: { label: 'Volunteer report', icon: 'i-lucide-car' },
  routeSheet: { label: 'Printed route sheet', icon: 'i-lucide-file-text' },
  handwritten: { label: 'Handwritten note', icon: 'i-lucide-pen-line' },
  aiDraft: { label: 'Drafted from voice note', icon: 'i-lucide-audio-lines' },
}

export const ratingInfo: Record<FeedbackRating, { title: string; icon: string }> = {
  smooth: { title: 'Smooth', icon: 'i-lucide-smile' },
  someIssues: { title: 'A few issues', icon: 'i-lucide-message-square-warning' },
  difficult: { title: 'Difficult', icon: 'i-lucide-cloud-rain' },
}

export const coverageInfo: Record<Coverage, { title: string; icon: string; tone: Tone }> = {
  covered: { title: 'Covered', icon: 'i-lucide-circle-check', tone: 'confirmed' },
  swapRequested: { title: 'Swap requested', icon: 'i-lucide-arrow-left-right', tone: 'attention' },
  awaitingApproval: { title: 'Awaiting approval', icon: 'i-lucide-hourglass', tone: 'pending' },
  open: { title: 'Needs coverage', icon: 'i-lucide-circle-alert', tone: 'danger' },
}

export const outcomeInfo: Record<DeliveryOutcome, { title: string; icon: string; tone: Tone }> = {
  handedToRecipient: { title: 'Handed to recipient', icon: 'i-lucide-hand', tone: 'confirmed' },
  leftAtDropOff: { title: 'Left at drop-off spot', icon: 'i-lucide-package', tone: 'confirmed' },
  noAnswer: { title: 'No one answered', icon: 'i-lucide-bell-off', tone: 'attention' },
  couldNotAccess: { title: "Couldn't get in", icon: 'i-lucide-lock', tone: 'attention' },
  wellnessConcern: { title: 'Concern about recipient', icon: 'i-lucide-heart-pulse', tone: 'danger' },
  other: { title: 'Something else', icon: 'i-lucide-message-circle-more', tone: 'muted' },
}

export const guidelines: { icon: string; text: string }[] = [
  { icon: 'i-lucide-clock', text: 'Deliver between 10 AM – 1 PM. Record the time of each delivery — some clients rely on that record.' },
  { icon: 'i-lucide-cross', text: 'If someone needs urgent help, call 911 first, then the coordinator.' },
  { icon: 'i-lucide-shield-check', text: "Recipient details are only for your assigned deliveries. Don't share or screenshot them." },
  { icon: 'i-lucide-messages-square', text: 'Unsure about an instruction? Ask the coordinator instead of guessing.' },
]


/** An icon that hints at what a volunteer's free-text note is about. The note itself goes in a tooltip. */
export function noteIcon(note: string): string {
  const n = note.toLowerCase()
  if (/\b(bike|bikes|biking|bicycle|cycl)/.test(n)) return 'i-lucide-bike'
  if (/\b(walk|walks|walking|on foot)\b/.test(n)) return 'i-lucide-footprints'
  if (/\b(bus|bart|transit|train)\b/.test(n)) return 'i-lucide-bus'
  if (/\b(car|drive|drives|driving|van)\b/.test(n)) return 'i-lucide-car'
  if (/\b(away|vacation|travel|out of town|traveling)\b/.test(n)) return 'i-lucide-plane'
  if (/\b(prefer|prefers|route|routes|area|neighborhood|berkeley|oakland)\b/.test(n)) return 'i-lucide-map-pin'
  if (/\b(before|after|morning|afternoon|noon|am|pm)\b/.test(n)) return 'i-lucide-clock'
  return 'i-lucide-sticky-note'
}

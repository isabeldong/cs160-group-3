// Display metadata (titles, icons, colors) for the model enums. Icons are Lucide
// stand-ins for the SF Symbols the iOS app uses.
import type { Component } from 'vue'
import {
  BellOff, Car, CheckCircle2, ClipboardList, CloudRain, FileText, Hand, HeartPulse, Hourglass,
  Key, Lock, MessageCircleMore, MessageSquareWarning, Package, PenLine, PhoneForwarded, ShoppingBag, Smile,
  AudioLines, ArrowLeftRight, AlertCircle, DoorOpen, Clock, Cross, ShieldCheck, MessagesSquare,
} from 'lucide-vue-next'
import type { Coverage, DeliveryOutcome, FeedbackRating, InstructionKind, NoteSource, Role } from './models'

/** Theme colors. Components turn a tone into literal Tailwind classes (see utils/tones.ts). */
export type Tone = 'accent' | 'attention' | 'confirmed' | 'danger' | 'pending' | 'muted'

export const roleInfo: Record<Role, { title: string; icon: Component; pitch: string }> = {
  volunteer: { title: 'Volunteer', icon: Car, pitch: "Deliver meals, check each stop's instructions, and swap shifts." },
  coordinator: { title: 'Coordinator', icon: ClipboardList, pitch: 'Keep routes covered, confirm instruction changes, and follow up on problems.' },
}

export const kindInfo: Record<InstructionKind, { title: string; icon: Component }> = {
  entry: { title: 'How to get in', icon: Key },
  dropOff: { title: 'Drop-off', icon: ShoppingBag },
  communication: { title: 'At the door', icon: DoorOpen },
  noAnswer: { title: 'If no one answers', icon: PhoneForwarded },
}

export const sourceInfo: Record<NoteSource, { label: string; icon: Component }> = {
  coordinator: { label: 'Coordinator', icon: ShieldCheck },
  volunteer: { label: 'Volunteer report', icon: Car },
  routeSheet: { label: 'Printed route sheet', icon: FileText },
  handwritten: { label: 'Handwritten note', icon: PenLine },
  aiDraft: { label: 'Drafted from voice note', icon: AudioLines },
}

export const ratingInfo: Record<FeedbackRating, { title: string; icon: Component }> = {
  smooth: { title: 'Smooth', icon: Smile },
  someIssues: { title: 'A few issues', icon: MessageSquareWarning },
  difficult: { title: 'Difficult', icon: CloudRain },
}

export const coverageInfo: Record<Coverage, { title: string; icon: Component; tone: Tone }> = {
  covered: { title: 'Covered', icon: CheckCircle2, tone: 'confirmed' },
  swapRequested: { title: 'Swap requested', icon: ArrowLeftRight, tone: 'attention' },
  awaitingApproval: { title: 'Awaiting approval', icon: Hourglass, tone: 'pending' },
  open: { title: 'Needs coverage', icon: AlertCircle, tone: 'danger' },
}

export const outcomeInfo: Record<DeliveryOutcome, { title: string; icon: Component; tone: Tone }> = {
  handedToRecipient: { title: 'Handed to recipient', icon: Hand, tone: 'confirmed' },
  leftAtDropOff: { title: 'Left at drop-off spot', icon: Package, tone: 'confirmed' },
  noAnswer: { title: 'No one answered', icon: BellOff, tone: 'attention' },
  couldNotAccess: { title: "Couldn't get in", icon: Lock, tone: 'attention' },
  wellnessConcern: { title: 'Concern about recipient', icon: HeartPulse, tone: 'danger' },
  other: { title: 'Something else', icon: MessageCircleMore, tone: 'muted' },
}

export const guidelines: { icon: Component; text: string }[] = [
  { icon: Clock, text: 'Deliver between 10 AM – 1 PM. Record the time of each delivery — some clients rely on that record.' },
  { icon: Cross, text: 'If someone needs urgent help, call 911 first, then the coordinator.' },
  { icon: ShieldCheck, text: "Recipient details are only for your assigned deliveries. Don't share or screenshot them." },
  { icon: MessagesSquare, text: 'Unsure about an instruction? Ask the coordinator instead of guessing.' },
]


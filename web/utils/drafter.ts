// Rules-based instruction drafter — a port of InstructionDrafter.heuristicDraft in
// ios/MealsHelper/Services/InstructionDrafter.swift. Used when the AI model isn't
// configured or fails. Shared by the browser and server/api/draft.post.ts.
import type { InstructionKind } from './models'

export type Drafts = Partial<Record<InstructionKind, string>>

const FILLERS = ['um', 'uh', 'like', 'you know', 'so', 'basically', 'okay', 'ok']

const KEYWORDS: [InstructionKind, string[]][] = [
  ['noAnswer', ['no answer', "doesn't answer", 'does not answer', 'not home', 'not there', 'no one answers', 'nobody answers']],
  ['entry', ['gate', 'code', 'buzz', 'entrance', 'door is locked', 'lobby', 'key', 'side door', 'front door', 'back door', 'ramp', 'elevator', 'stairs', 'keypad']],
  ['dropOff', ['leave', 'drop', 'porch', 'table', 'cooler', 'hand it', 'hand the', 'hand to', 'chair', 'mat', 'doorstep']],
  ['communication', ['hear', 'deaf', 'speak', 'spanish', 'language', 'knock', 'call her', 'call him', 'call ahead', 'ring', 'wait']],
]

const PUNCTUATION = /^[\p{P}]+|[\p{P}]+$/gu

function clean(sentence: string): string {
  const words = sentence.trim().split(' ').filter(Boolean)
  while (words.length && FILLERS.includes(words[0]!.toLowerCase().replace(PUNCTUATION, ''))) words.shift()
  let text = words.join(' ')
  for (const filler of [' um ', ' uh ', ' you know ']) {
    text = text.replace(new RegExp(filler, 'gi'), ' ')
  }
  text = text.replace(/^[\s,]+|[\s,]+$/g, '')
  return text ? text[0]!.toUpperCase() + text.slice(1) : text
}

export function heuristicDraft(raw: string): Drafts {
  const sentences = raw
    .replaceAll(' and then ', '. ')
    .split(/[.!?\n]/)
    .map(clean)
    .filter((s) => s.length > 3)

  const buckets: Partial<Record<InstructionKind, string[]>> = {}
  for (const sentence of sentences) {
    const lower = sentence.toLowerCase()
    const kind = KEYWORDS.find(([, words]) => words.some((w) => lower.includes(w)))?.[0] ?? 'dropOff'
    ;(buckets[kind] ??= []).push(sentence)
  }
  const drafts: Drafts = {}
  for (const [kind, list] of Object.entries(buckets) as [InstructionKind, string[]][]) {
    drafts[kind] = list.map((s) => s + '.').join(' ')
  }
  return drafts
}

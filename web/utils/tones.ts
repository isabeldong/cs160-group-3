import type { Tone } from './labels'

// Literal class strings per tone, so Tailwind's scanner sees every class.
export const toneText: Record<Tone, string> = {
  accent: 'text-accent', attention: 'text-attention', confirmed: 'text-confirmed',
  danger: 'text-danger', pending: 'text-pending', muted: 'text-muted',
}
/** The ~14% tint SwiftUI uses for pills and badges. */
export const toneTint: Record<Tone, string> = {
  accent: 'bg-accent/15', attention: 'bg-attention/15', confirmed: 'bg-confirmed/15',
  danger: 'bg-danger/15', pending: 'bg-pending/15', muted: 'bg-muted/15',
}
export const toneSolid: Record<Tone, string> = {
  accent: 'bg-accent', attention: 'bg-attention', confirmed: 'bg-confirmed',
  danger: 'bg-danger', pending: 'bg-pending', muted: 'bg-muted',
}
export const toneBorder: Record<Tone, string> = {
  accent: 'border-accent/30', attention: 'border-attention/30', confirmed: 'border-confirmed/30',
  danger: 'border-danger/30', pending: 'border-pending/30', muted: 'border-muted/30',
}

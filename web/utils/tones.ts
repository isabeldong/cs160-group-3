import type { Tone } from './labels'

/** Nuxt UI color for each tone (see app.config.ts). */
export const toneColor = {
  accent: 'primary', attention: 'warning', confirmed: 'success', danger: 'error', pending: 'info', muted: 'neutral',
} as const satisfies Record<Tone, string>

// Literal class strings per tone, so Tailwind's scanner sees every class.
export const toneText: Record<Tone, string> = {
  accent: 'text-primary', attention: 'text-warning', confirmed: 'text-success',
  danger: 'text-error', pending: 'text-info', muted: 'text-muted',
}
export const toneBg: Record<Tone, string> = {
  accent: 'bg-primary', attention: 'bg-warning', confirmed: 'bg-success',
  danger: 'bg-error', pending: 'bg-info', muted: 'bg-neutral-400',
}

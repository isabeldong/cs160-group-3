import type { Recipient } from './models'

export function phoneLink(number: string | null | undefined): string | null {
  if (!number) return null
  const digits = number.replace(/[^\d+]/g, '')
  return digits ? `tel:${digits}` : null
}

const isApplePlatform = () =>
  typeof navigator !== 'undefined' && /iPhone|iPad|iPod|Macintosh/.test(navigator.userAgent)

/** Apple Maps on Apple devices, Google Maps everywhere else (opens the native app on Android). */
export function directionsLink(r: Recipient) {
  const q = encodeURIComponent(r.address)
  return isApplePlatform()
    ? `https://maps.apple.com/?daddr=${r.latitude},${r.longitude}&q=${q}&dirflg=d`
    : `https://www.google.com/maps/dir/?api=1&destination=${r.latitude},${r.longitude}&travelmode=driving`
}

export function openLink(url: string | null) {
  if (!url) return
  if (url.startsWith('tel:')) window.location.href = url
  else window.open(url, '_blank', 'noopener')
}

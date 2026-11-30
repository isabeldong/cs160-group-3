// Date helpers matching the iOS app's formatting (Theme.swift) and Calendar usage.

export const startOfDay = (d: Date) => new Date(d.getFullYear(), d.getMonth(), d.getDate())
export const addDays = (d: Date, n: number) => new Date(d.getFullYear(), d.getMonth(), d.getDate() + n, d.getHours(), d.getMinutes(), d.getSeconds())
export const isSameDay = (a: Date, b: Date) =>
  a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate()
export const isToday = (d: Date) => isSameDay(d, new Date())
export const isPast = (d: Date) => d < startOfDay(new Date())
export const atTime = (day: Date, hour: number, minute = 0) =>
  new Date(day.getFullYear(), day.getMonth(), day.getDate(), hour, minute, 0)

/** Sunday-start week, like Calendar.current in the US locale. */
export function weekInterval(d: Date) {
  const start = addDays(startOfDay(d), -d.getDay())
  return { start, end: addDays(start, 7) }
}

const fmt = (d: Date, o: Intl.DateTimeFormatOptions) => d.toLocaleString(undefined, o)

export const timeOf = (d: Date) => fmt(d, { hour: 'numeric', minute: '2-digit' })
/** "Wednesday, November 25" */
export const longDay = (d: Date) => fmt(d, { weekday: 'long', month: 'long', day: 'numeric' })
export const weekdayLong = (d: Date) => fmt(d, { weekday: 'long' })
export const weekdayAbbrev = (d: Date) => fmt(d, { weekday: 'short' })
export const monthDay = (d: Date) => fmt(d, { month: 'short', day: 'numeric' })

/** "Today", "Tomorrow", "Yesterday", or "Wed, Nov 25". */
export function dayTitle(d: Date) {
  const today = startOfDay(new Date())
  if (isSameDay(d, today)) return 'Today'
  if (isSameDay(d, addDays(today, 1))) return 'Tomorrow'
  if (isSameDay(d, addDays(today, -1))) return 'Yesterday'
  return fmt(d, { weekday: 'short', month: 'short', day: 'numeric' })
}

/** "today at 10:42 AM", "yesterday at 3:10 PM", "Nov 20". */
export function stamp(d: Date) {
  const today = startOfDay(new Date())
  if (isSameDay(d, today)) return `today at ${timeOf(d)}`
  if (isSameDay(d, addDays(today, -1))) return `yesterday at ${timeOf(d)}`
  return monthDay(d)
}

/** yyyy-mm-dd in local time, for <input type="date">. */
export const toDateInput = (d: Date) =>
  `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
export function fromDateInput(s: string) {
  const [y, m, d] = s.split('-').map(Number)
  return new Date(y!, (m ?? 1) - 1, d ?? 1)
}

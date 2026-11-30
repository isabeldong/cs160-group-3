/** Turns Supabase/Auth errors into something a volunteer can read (friendlyMessage in Swift). */
export function friendlyMessage(error: unknown): string {
  const message = error instanceof Error ? error.message : typeof error === 'object' && error && 'message' in error ? String((error as { message: unknown }).message) : String(error)
  const lower = message.toLowerCase()
  if (lower.includes('invalid login')) return "That email and password don't match an account."
  if (lower.includes('not confirmed')) return 'Please confirm your email first — check your inbox for the link.'
  if (lower.includes('already registered')) return 'An account with this email already exists. Try signing in.'
  if (lower.includes('rate limit'))
    return "We couldn't send the confirmation email right now. Wait a few minutes and try again, or ask your coordinator for help."
  if (lower.includes('schema cache') || lower.includes('does not exist'))
    return "The app's database isn't set up yet. Ask the coordinator who runs it to finish setup."
  if (lower.includes('password') && lower.includes('at least'))
    return 'Use a password with at least 8 characters.'
  if (lower.includes('failed to fetch') || lower.includes('networkerror') || lower.includes('load failed'))
    return "Can't reach the server. Check your connection and try again."
  return message || 'Something went wrong.'
}

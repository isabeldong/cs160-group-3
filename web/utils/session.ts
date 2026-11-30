import { watch } from 'vue'

/** Where a signed-in user lands. */
export function homePath() {
  const store = useStore()
  if (!store.currentUser) return '/missing-profile'
  return store.currentUser.role === 'coordinator' ? '/overview' : '/today'
}

/** Resolves once the session is known and (if signed in) the data has loaded. */
export function whenSettled(): Promise<void> {
  const store = useStore()
  return new Promise((resolve) => {
    const done = () => store.phase === 'ready' || store.phase === 'signedOut'
    if (done()) return resolve()
    const stop = watch(() => store.phase, () => { if (done()) { stop(); resolve() } })
  })
}

import { homePath, whenSettled } from '~/utils/session'

declare module '#app' {
  interface PageMeta {
    /** Reachable while signed out (welcome, sign-in, sign-up). */
    public?: boolean
    /** Only for this role; others are sent home. */
    role?: 'volunteer' | 'coordinator'
  }
}

export default defineNuxtRouteMiddleware(async (to) => {
  await whenSettled()
  const store = useStore()
  const signedIn = store.phase === 'ready'

  if (!signedIn) return to.meta.public ? undefined : navigateTo('/welcome', { replace: true })
  if (to.meta.public || to.path === '/') return navigateTo(homePath(), { replace: true })
  if (to.path === '/missing-profile') return store.currentUser ? navigateTo(homePath(), { replace: true }) : undefined
  if (!store.currentUser) return navigateTo('/missing-profile', { replace: true })
  if (to.meta.role && to.meta.role !== store.currentUser.role) return navigateTo(homePath(), { replace: true })
})

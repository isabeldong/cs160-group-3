import { watch } from 'vue'
import { homePath } from '~/utils/session'

export default defineNuxtPlugin((nuxtApp) => {
  const store = useStore()
  store.start()

  // Follow sign-in / sign-out after the first navigation.
  const router = useRouter()
  watch(() => store.phase, (phase) => {
    const route = router.currentRoute.value
    // The first navigation is still pending: the auth middleware handles it.
    if (!route.matched.length) return
    const isPublic = !!route.meta.public
    if (phase === 'signedOut' && !isPublic) void router.replace('/welcome')
    if (phase === 'ready' && (isPublic || route.path === '/')) void router.replace(homePath())
  })

  nuxtApp.hook('app:error', (error) => store.show(error))
})

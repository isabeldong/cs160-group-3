<script setup lang="ts">
// Pages set a short title; the app name follows it in the tab.
useHead({ titleTemplate: (title) => (title ? `${title} · Meals Helper` : 'Meals on Wheels Helper') })
const store = useStore()
const toast = useToast()
// The router's route, not useRoute(): that one only updates once <NuxtPage> renders.
const route = useRouter().currentRoute
// Also hold the page back while a sign-out redirect is pending, so signed-in pages never
// render without a user.
const settling = computed(() =>
  store.phase === 'starting' || store.phase === 'loading' || (store.phase === 'signedOut' && !route.value.meta.public))

// Server errors (failed saves, lost connection) show as a toast without blocking the screen.
watch(() => store.errorMessage, (message) => {
  if (!message) return
  toast.add({ title: message, color: 'error', icon: 'i-lucide-triangle-alert', duration: 7000 })
  store.errorMessage = null
})

// A change that didn't reach the server stays on screen until it's dismissed: a coordinator
// must not walk away thinking an edit saved when it didn't.
watch(() => store.saveFailure, (message) => {
  if (message) toast.add({ id: 'save-failure', title: 'Not saved', description: message, color: 'error', icon: 'i-lucide-cloud-off', duration: 0 })
  else toast.remove('save-failure')
})

// Coordinators hear about a delivery problem as soon as it's reported: the volunteer may be
// standing at the door waiting for a decision.
watch(() => store.incomingIssues.length, () => {
  for (const report of store.incomingIssues.splice(0)) {
    const who = store.person(report.volunteerID)
    const recipient = store.recipient(report.recipientID)
    const call = phoneLink(who?.phone)
    toast.add({
      title: `${outcomeInfo[report.outcome].title}${recipient ? ` · ${displayName(recipient)}` : ''}`,
      description: [who ? `Reported by ${who.name} at ${timeOf(report.timestamp)}` : null, report.note || null].filter(Boolean).join('. '),
      color: outcomeInfo[report.outcome].tone === 'danger' ? 'error' : 'warning',
      icon: outcomeInfo[report.outcome].icon,
      duration: 0,
      actions: [
        ...(call ? [{ label: `Call ${who ? firstName(who.name) : 'volunteer'}`, icon: 'i-lucide-phone', to: call, color: 'neutral' as const, variant: 'outline' as const }] : []),
        { label: 'Open', to: `/follow-ups/${report.id}`, color: 'neutral' as const, variant: 'outline' as const },
      ],
    })
  }
})

// Don't let the tab close while a write is still in flight.
const guard = (e: BeforeUnloadEvent) => { if (store.pendingSaves > 0) e.preventDefault() }
onMounted(() => window.addEventListener('beforeunload', guard))
onBeforeUnmount(() => window.removeEventListener('beforeunload', guard))
</script>

<template>
  <UApp :toaster="{ position: 'top-center' }">
    <div v-if="settling" class="flex min-h-dvh items-center justify-center">
      <Spinner size="size-6" />
    </div>
    <NuxtLayout v-else>
      <NuxtPage />
    </NuxtLayout>
  </UApp>
</template>

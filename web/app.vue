<script setup lang="ts">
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

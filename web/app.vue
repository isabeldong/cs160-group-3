<script setup lang="ts">
import { ShoppingBag } from 'lucide-vue-next'
const store = useStore()
// The router's route, not useRoute(): that one only updates once <NuxtPage> renders.
const route = useRouter().currentRoute
// Also hold the page back while a sign-out redirect is pending, so signed-in pages never
// render without a user.
const settling = computed(() =>
  store.phase === 'starting' || store.phase === 'loading' || (store.phase === 'signedOut' && !route.value.meta.public))
</script>

<template>
  <div>
    <div v-if="settling" class="flex min-h-dvh flex-col items-center justify-center gap-4 bg-surface">
      <ShoppingBag class="size-11 text-accent" :stroke-width="2.25" />
      <Spinner />
    </div>
    <NuxtLayout v-else>
      <NuxtPage />
    </NuxtLayout>
    <ErrorBanner />
  </div>
</template>

<script setup lang="ts">
import { UserX } from 'lucide-vue-next'
definePageMeta({ layout: 'bare' })
const store = useStore()
const busy = ref(false)
async function retry() {
  busy.value = true
  await store.reload()
  busy.value = false
  if (store.currentUser) await navigateTo(homePath(), { replace: true })
}
</script>
<template>
  <div class="mx-auto flex min-h-dvh max-w-md flex-col justify-center gap-4 p-6">
    <EmptyState :icon="UserX" title="Couldn't load your profile" description="Check your connection and try again." />
    <BigButton :loading="busy" @click="retry">Try again</BigButton>
    <button type="button" class="py-2 text-accent" @click="store.signOut()">Sign out</button>
  </div>
</template>

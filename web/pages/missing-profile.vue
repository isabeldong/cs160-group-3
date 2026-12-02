<script setup lang="ts">
definePageMeta({ layout: 'bare' })
const store = useStore()
const busy = ref(false)
async function retry() {
  busy.value = true
  await store.reload()
  busy.value = false
  if (store.currentUser) await navigateTo(homePath(), { replace: true })
}
useHead({ title: 'Profile not found' })
</script>
<template>
  <div class="mx-auto flex min-h-dvh max-w-sm flex-col justify-center gap-4 p-6">
    <div class="flex flex-col gap-1">
      <h1 class="text-2xl text-highlighted">No profile for this account</h1>
    </div>
    <BigButton :loading="busy" icon="i-lucide-refresh-cw" @click="retry">Try again</BigButton>
    <UButton label="Sign out" icon="i-lucide-log-out" color="neutral" variant="ghost" class="justify-center" @click="store.signOut()" />
  </div>
</template>

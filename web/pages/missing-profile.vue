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
</script>
<template>
  <div class="mx-auto flex min-h-dvh max-w-sm flex-col justify-center gap-4 p-6">
    <div class="flex flex-col gap-1">
      <h1 class="text-xl font-semibold text-highlighted">We couldn't load your profile</h1>
      <p class="text-sm text-muted">You're signed in, but there's no volunteer or coordinator profile for this account yet. Try again, or ask your coordinator to check your account.</p>
    </div>
    <BigButton :loading="busy" @click="retry">Try again</BigButton>
    <UButton label="Sign out" color="neutral" variant="ghost" class="justify-center" @click="store.signOut()" />
  </div>
</template>

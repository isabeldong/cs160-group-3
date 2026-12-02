<script setup lang="ts">
definePageMeta({ layout: 'bare', public: true })
useHead({ title: null })

const store = useStore()
const signingInAs = ref<string | null>(null)

async function demo(email: string) {
  signingInAs.value = email
  try {
    await store.signIn(email, DEMO.password)
  } catch (error) {
    store.show(error)
    signingInAs.value = null
  }
}
</script>

<template>
  <div class="mx-auto flex min-h-dvh w-full max-w-sm flex-col justify-center gap-10 px-6 py-[max(2rem,env(safe-area-inset-top))]">
    <div class="flex flex-col gap-2">
      <AppLogo size="lg" />
      <p class="text-sm text-muted">{{ Program.name }}</p>
    </div>

    <div class="flex flex-col gap-2.5">
      <BigButton to="/sign-in" icon="i-lucide-log-in">Sign in</BigButton>
      <BigButton to="/sign-up" kind="secondary" icon="i-lucide-user-plus">Create account</BigButton>
    </div>

    <div class="flex flex-col gap-2 border-t-2 border-default pt-5">
      <p class="eyebrow">Demo</p>
      <div class="flex gap-2">
        <UButton v-for="d in [{ t: 'Volunteer', i: 'i-lucide-car', e: DEMO.volunteerEmail }, { t: 'Coordinator', i: 'i-lucide-clipboard-list', e: DEMO.coordinatorEmail }]" :key="d.e"
          :label="d.t" :icon="d.i" color="neutral" variant="outline" class="flex-1 justify-center bg-card"
          :loading="signingInAs === d.e" :disabled="!!signingInAs && signingInAs !== d.e" @click="demo(d.e)" />
      </div>
    </div>
  </div>
</template>

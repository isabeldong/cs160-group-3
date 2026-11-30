<script setup lang="ts">
definePageMeta({ layout: 'bare', public: true })
useHead({ title: 'Meals on Wheels Helper' })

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
  <div class="mx-auto flex min-h-dvh w-full max-w-sm flex-col justify-center gap-8 px-6 py-[max(2rem,env(safe-area-inset-top))]">
    <div class="flex flex-col gap-2">
      <p class="text-sm font-medium text-primary">{{ Program.name }}</p>
      <h1 class="text-2xl font-semibold text-highlighted">Meals on Wheels Helper</h1>
      <p class="text-muted">Up-to-date delivery instructions for volunteers, and a shift schedule coordinators can keep covered.</p>
    </div>

    <div class="flex flex-col gap-2.5">
      <BigButton to="/sign-up">Create an account</BigButton>
      <BigButton to="/sign-in" kind="secondary">Sign in</BigButton>
    </div>

    <div class="flex flex-col gap-2 border-t border-default pt-6">
      <p class="text-sm text-muted">Just looking? Try a demo account:</p>
      <div class="flex gap-2">
        <UButton v-for="d in [{ t: 'Volunteer', e: DEMO.volunteerEmail }, { t: 'Coordinator', e: DEMO.coordinatorEmail }]" :key="d.e"
          :label="d.t" color="neutral" variant="soft" class="flex-1 justify-center"
          :loading="signingInAs === d.e" :disabled="!!signingInAs && signingInAs !== d.e" @click="demo(d.e)" />
      </div>
    </div>
  </div>
</template>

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
const points = [
  { icon: 'i-lucide-key-round', text: 'How to get in, before you leave the car' },
  { icon: 'i-lucide-badge-check', text: 'Instructions a coordinator has confirmed' },
  { icon: 'i-lucide-calendar-heart', text: 'Swap a shift without the phone tag' },
]
</script>

<template>
  <div class="mx-auto flex min-h-dvh w-full max-w-sm flex-col justify-center gap-8 px-6 py-[max(2rem,env(safe-area-inset-top))]">
    <AppLogo size="lg" />

    <div class="flex flex-col gap-3">
      <h1 class="text-3xl leading-tight text-highlighted">A warm meal, delivered right.</h1>
      <p class="text-muted">For {{ Program.name }} volunteers and the coordinators who keep every route covered.</p>
      <ul class="mt-2 flex flex-col gap-2.5">
        <li v-for="p in points" :key="p.text" class="flex items-center gap-3 text-sm">
          <span class="inline-flex size-8 shrink-0 items-center justify-center rounded-full bg-brown-100 text-brown-700"><UIcon :name="p.icon" class="size-4" /></span>
          {{ p.text }}
        </li>
      </ul>
    </div>

    <div class="flex flex-col gap-2.5">
      <BigButton to="/sign-up">Create an account</BigButton>
      <BigButton to="/sign-in" kind="secondary">Sign in</BigButton>
    </div>

    <div class="flex flex-col gap-2 rounded-2xl bg-brown-100/70 p-4">
      <p class="text-sm text-toned">Just looking around? Try a demo account.</p>
      <div class="flex gap-2">
        <UButton v-for="d in [{ t: 'Volunteer', i: 'i-lucide-car', e: DEMO.volunteerEmail }, { t: 'Coordinator', i: 'i-lucide-clipboard-list', e: DEMO.coordinatorEmail }]" :key="d.e"
          :label="d.t" :icon="d.i" color="neutral" variant="outline" class="flex-1 justify-center bg-card"
          :loading="signingInAs === d.e" :disabled="!!signingInAs && signingInAs !== d.e" @click="demo(d.e)" />
      </div>
    </div>
  </div>
</template>

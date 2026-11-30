<script setup lang="ts">
import { ArrowLeftRight, BadgeCheck, Car, ClipboardList, Key, ShoppingBag } from 'lucide-vue-next'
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
const features = [
  { icon: Key, text: 'Know how to get in before you leave the car' },
  { icon: BadgeCheck, text: 'See who confirmed each instruction, and when' },
  { icon: ArrowLeftRight, text: 'Swap shifts without the phone tag' },
]
</script>

<template>
  <div class="flex min-h-dvh flex-col bg-gradient-to-b from-accent/20 via-surface to-surface px-6 pb-[max(1.5rem,env(safe-area-inset-bottom))] pt-[max(1.5rem,env(safe-area-inset-top))]">
    <div class="mx-auto flex w-full max-w-md flex-1 flex-col">
      <div class="flex flex-1 flex-col items-center justify-center gap-5 py-8">
        <div class="flex size-28 items-center justify-center rounded-[32px] bg-gradient-to-b from-accent/90 to-accent shadow-[0_10px_30px] shadow-accent/35">
          <ShoppingBag class="size-[52px] text-white" :stroke-width="2.25" />
        </div>
        <div class="flex flex-col gap-2 text-center">
          <h1 class="text-[34px] font-bold leading-tight">Meals on Wheels Helper</h1>
          <p class="text-xl text-muted">Current instructions for every stop.<br>Covered routes for every day.</p>
        </div>
        <ul class="mt-3 flex flex-col gap-3.5">
          <li v-for="f in features" :key="f.text" class="flex items-center gap-3.5">
            <IconBadge :icon="f.icon" :size="34" />
            <span class="text-[15px] font-medium">{{ f.text }}</span>
          </li>
        </ul>
      </div>

      <div class="flex flex-col gap-3">
        <BigButton to="/sign-up">Create an account</BigButton>
        <BigButton to="/sign-in" kind="secondary">Sign in with email</BigButton>
        <div class="mt-2 flex flex-col gap-2">
          <p class="text-center text-[13px] font-semibold text-muted">Explore the demo</p>
          <div class="flex gap-2.5">
            <button v-for="d in [{ t: 'Volunteer', i: Car, e: DEMO.volunteerEmail }, { t: 'Coordinator', i: ClipboardList, e: DEMO.coordinatorEmail }]" :key="d.e"
              type="button" :disabled="!!signingInAs"
              class="flex min-h-11 flex-1 items-center justify-center gap-2 rounded-full bg-card/70 text-[15px] font-semibold shadow-sm backdrop-blur disabled:opacity-60"
              @click="demo(d.e)">
              <Spinner v-if="signingInAs === d.e" size="size-4" /><component :is="d.i" v-else class="size-4" />{{ d.t }}
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

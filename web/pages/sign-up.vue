<script setup lang="ts">
import { AlertCircle, BadgeCheck, Calendar, CheckCircle2, Circle, Key, Mail, MessageSquareWarning, Phone, Users, AudioLines } from 'lucide-vue-next'
import type { Role } from '~/utils/models'
// Sign-up onboarding: role → details → availability (volunteers) → how it works.
definePageMeta({ layout: 'bare', public: true })
useHead({ title: 'Create an account · Meals Helper' })

type Step = 'role' | 'details' | 'availability' | 'ready'
const store = useStore()
const step = ref<Step>('role')
const role = ref<Role>('volunteer')
const name = ref('')
const email = ref('')
const phone = ref('')
const password = ref('')
const days = ref(week())
const availabilityNote = ref('')
const error = ref<string | null>(null)
const submitting = ref(false)
const confirmationSentTo = ref<string | null>(null)

const steps = computed<Step[]>(() => (role.value === 'volunteer' ? ['role', 'details', 'availability', 'ready'] : ['role', 'details', 'ready']))
const index = computed(() => Math.max(0, steps.value.indexOf(step.value)))
const canContinue = computed(() =>
  step.value !== 'details' || (!!name.value.trim() && email.value.includes('@') && email.value.includes('.') && password.value.length >= 8))

const readyItems = computed(() => role.value === 'volunteer'
  ? [
      { icon: Users, title: 'Check in at pickup', detail: 'Walk through the route with your coordinator and ask about anything unclear.' },
      { icon: Key, title: 'Open each stop before you get out', detail: 'How to get in and where to leave the meal are at the top.' },
      { icon: BadgeCheck, title: "Trust what's confirmed", detail: 'Every instruction shows who confirmed it and when. Conflicting notes are shown side by side.' },
      { icon: Phone, title: 'Not going as planned?', detail: "The program's next step is on every stop, with one tap to call the coordinator." },
    ]
  : [
      { icon: Calendar, title: 'Keep routes covered', detail: 'See open shifts and swap requests, and assign volunteers by availability.' },
      { icon: BadgeCheck, title: 'Confirm changes once', detail: 'Update the shared recipient record and every volunteer on that route sees it.' },
      { icon: AudioLines, title: 'Speak an update', detail: "Record a quick voice note — AI drafts the instruction, and you review it before it's published." },
      { icon: MessageSquareWarning, title: 'Follow up on problems', detail: 'Missed deliveries and concerns land in one list.' },
    ])

function back() {
  if (index.value > 0) step.value = steps.value[index.value - 1]!
  else void navigateTo('/welcome')
}

async function next() {
  error.value = null
  if (step.value !== 'ready') {
    step.value = steps.value[index.value + 1]!
    return
  }
  submitting.value = true
  const person = {
    name: name.value.trim(), email: email.value.trim().toLowerCase(), phone: phone.value, role: role.value,
    availability: days.value, availabilityNote: availabilityNote.value,
  }
  try {
    // Signed in right away (no email confirmation) → the store switches to the app.
    if (await store.signUp(person, password.value)) confirmationSentTo.value = person.email
  } catch (e) {
    error.value = friendlyMessage(e)
  }
  submitting.value = false
}
</script>

<template>
  <div class="mx-auto flex min-h-dvh w-full max-w-md flex-col px-6">
    <!-- Check your email -->
    <div v-if="confirmationSentTo" class="flex flex-1 flex-col items-center justify-center gap-5 py-6 text-center">
      <IconBadge :icon="Mail" :size="88" />
      <h1 class="text-[34px] font-bold">Check your email</h1>
      <p class="text-muted">We sent a confirmation link to <strong class="text-ink">{{ confirmationSentTo }}</strong>. Open it, then come back and sign in.</p>
      <BigButton to="/sign-in" class="mt-auto">Back to sign in</BigButton>
    </div>

    <template v-else>
      <div class="sticky top-0 z-10 -mx-6 bg-surface/85 px-6 pt-[env(safe-area-inset-top)] backdrop-blur">
        <div class="flex min-h-12 items-center">
          <button type="button" class="text-[17px] text-accent" @click="back">{{ index > 0 ? '‹ Back' : 'Cancel' }}</button>
        </div>
        <div class="h-1 overflow-hidden rounded-full bg-line">
          <div class="h-full rounded-full bg-accent transition-all duration-300" :style="{ width: `${((index + 1) / steps.length) * 100}%` }" />
        </div>
      </div>

      <form class="flex flex-1 flex-col" @submit.prevent="canContinue && next()">
        <div :key="step" class="flex flex-col gap-5 py-6 [animation:step-in_.25s_ease-out]">
          <template v-if="step === 'role'">
            <div><h1 class="text-[34px] font-bold">How will you help?</h1><p class="text-muted">You can be a volunteer or a coordinator.</p></div>
            <button v-for="r in ROLES" :key="r" type="button" :aria-pressed="role === r"
              :class="['flex items-center gap-4 rounded-card border-2 bg-card p-4 text-left', role === r ? 'border-accent' : 'border-transparent']"
              @click="role = r">
              <IconBadge :icon="roleInfo[r].icon" :size="48" :solid="role === r" />
              <span class="flex flex-1 flex-col gap-1"><span class="font-semibold">{{ roleInfo[r].title }}</span><span class="text-[15px] text-muted">{{ roleInfo[r].pitch }}</span></span>
              <CheckCircle2 v-if="role === r" class="size-7 text-accent" /><Circle v-else class="size-7 text-muted" />
            </button>
          </template>

          <template v-else-if="step === 'details'">
            <div>
              <h1 class="text-[34px] font-bold">About you</h1>
              <p class="text-muted">{{ role === 'volunteer' ? 'Your coordinator uses this to reach you about your routes.' : 'Volunteers will see this when they need to reach you.' }}</p>
            </div>
            <label class="flex flex-col gap-1.5"><span class="label">Full name</span><input v-model="name" autocomplete="name" class="field" placeholder="Full name"></label>
            <label class="flex flex-col gap-1.5"><span class="label">Email</span><input v-model="email" type="email" autocomplete="email" autocapitalize="off" spellcheck="false" class="field" placeholder="Email"></label>
            <label class="flex flex-col gap-1.5"><span class="label">Phone</span><input v-model="phone" type="tel" autocomplete="tel" class="field" placeholder="Phone"></label>
            <label class="flex flex-col gap-1.5"><span class="label">Password</span><input v-model="password" type="password" autocomplete="new-password" class="field" placeholder="At least 8 characters"></label>
          </template>

          <template v-else-if="step === 'availability'">
            <div>
              <h1 class="text-[34px] font-bold">When can you deliver?</h1>
              <p class="text-muted">Deliveries run {{ Program.deliveryWindow }}, with pickup at {{ Program.pickupTime }}. You can change this anytime.</p>
            </div>
            <AvailabilityEditor v-model:days="days" v-model:note="availabilityNote" />
          </template>

          <template v-else>
            <div><h1 class="text-[34px] font-bold">You're all set, {{ firstName(name.trim()) }}</h1><p class="text-muted">Here's how a shift works.</p></div>
            <div v-for="item in readyItems" :key="item.title" class="flex items-start gap-3.5">
              <IconBadge :icon="item.icon" :size="40" />
              <div><p class="font-semibold">{{ item.title }}</p><p class="text-[15px] text-muted">{{ item.detail }}</p></div>
            </div>
          </template>
        </div>

        <div class="sticky bottom-0 mt-auto flex flex-col gap-2 bg-surface/85 pb-[max(1.5rem,env(safe-area-inset-bottom))] pt-3 backdrop-blur">
          <p v-if="error" class="flex items-center gap-1.5 text-[13px] text-danger"><AlertCircle class="size-4 shrink-0" />{{ error }}</p>
          <BigButton type="submit" :loading="submitting" :disabled="!canContinue">{{ step === 'ready' ? 'Create account' : 'Continue' }}</BigButton>
        </div>
      </form>
    </template>
  </div>
</template>

<style>
@keyframes step-in { from { transform: translateX(24px); opacity: 0; } }
@media (prefers-reduced-motion: reduce) { [class*="step-in"] { animation: none !important; } }
</style>

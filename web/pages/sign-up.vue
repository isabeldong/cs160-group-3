<script setup lang="ts">
import type { Role } from '~/utils/models'
// Sign-up: role → details → availability (volunteers) → how a shift works.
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
const emailOK = computed(() => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.value.trim()))
const canContinue = computed(() => step.value !== 'details' || (!!name.value.trim() && emailOK.value && password.value.length >= 8))
const roleItems = ROLES.map((r) => ({ value: r, label: roleInfo[r].title, description: roleInfo[r].pitch }))

const readyItems = computed(() => role.value === 'volunteer'
  ? [
      { title: 'Check in at pickup', detail: 'Walk through the route with your coordinator and ask about anything unclear.' },
      { title: 'Open each stop before you get out', detail: 'How to get in and where to leave the meal are at the top.' },
      { title: "Trust what's confirmed", detail: 'Every instruction shows who confirmed it and when. If two notes disagree, you see both.' },
      { title: 'If something goes wrong', detail: "Each stop lists the program's next step, with a button to call the coordinator." },
    ]
  : [
      { title: 'Keep routes covered', detail: 'See open shifts and swap requests, and assign volunteers by availability.' },
      { title: 'Confirm changes once', detail: 'Update a recipient record and every volunteer on that route sees it.' },
      { title: 'Speak an update', detail: 'Record a quick voice note and get a draft instruction to review before it goes out.' },
      { title: 'Follow up on problems', detail: 'Missed deliveries and concerns land in one list.' },
    ])

const titles: Record<Step, string> = {
  role: 'How will you help?', details: 'About you', availability: 'When can you deliver?', ready: 'Before your first shift',
}

function back() {
  error.value = null
  if (index.value > 0) step.value = steps.value[index.value - 1]!
  else void navigateTo('/welcome')
}

async function next() {
  if (!canContinue.value) return
  error.value = null
  if (step.value !== 'ready') {
    step.value = steps.value[index.value + 1]!
    return
  }
  submitting.value = true
  const person = {
    name: name.value.trim(), email: email.value.trim().toLowerCase(), phone: phone.value.trim(), role: role.value,
    availability: days.value, availabilityNote: availabilityNote.value,
  }
  try {
    // Signed in right away (no email confirmation) → the store switches to the app.
    if (await store.signUp(person, password.value)) confirmationSentTo.value = person.email
  } catch (e) {
    error.value = friendlyMessage(e)
    // Most sign-up errors are about the email or password: send them back to fix it.
    if (/email|password|account/i.test(error.value)) step.value = 'details'
  }
  submitting.value = false
}
</script>

<template>
  <div class="mx-auto flex min-h-dvh w-full max-w-md flex-col px-6 pt-[max(1rem,env(safe-area-inset-top))]">
    <!-- Check your email -->
    <div v-if="confirmationSentTo" class="flex flex-1 flex-col justify-center gap-4">
      <UIcon name="i-lucide-mail-check" class="size-8 text-primary" />
      <h1 class="text-2xl font-semibold text-highlighted">Check your email</h1>
      <p class="text-muted">We sent a confirmation link to <span class="font-medium text-highlighted">{{ confirmationSentTo }}</span>. Open it on this device and you'll be signed in.</p>
      <BigButton to="/sign-in" kind="secondary" class="mt-4">Back to sign in</BigButton>
    </div>

    <template v-else>
      <div class="flex items-center justify-between">
        <UButton :icon="index > 0 ? 'i-lucide-chevron-left' : undefined" :label="index > 0 ? 'Back' : 'Cancel'" color="neutral" variant="ghost" class="-ml-2.5" @click="back" />
        <span class="text-xs text-muted">Step {{ index + 1 }} of {{ steps.length }}</span>
      </div>
      <UProgress :model-value="index + 1" :max="steps.length" size="xs" class="mt-1" />

      <form class="flex flex-1 flex-col" novalidate @submit.prevent="next">
        <div class="flex flex-col gap-5 py-8">
          <h1 class="text-2xl font-semibold text-highlighted">
            {{ step === 'ready' ? `Thanks, ${firstName(name.trim())}. ${titles.ready}:` : titles[step] }}
          </h1>

          <URadioGroup v-if="step === 'role'" v-model="role" :items="roleItems" variant="card" size="lg" />

          <template v-else-if="step === 'details'">
            <p class="-mt-3 text-sm text-muted">{{ role === 'volunteer' ? 'Your coordinator uses this to reach you about your routes.' : 'Volunteers see this when they need to reach you.' }}</p>
            <UFormField label="Full name" required>
              <UInput v-model="name" autocomplete="name" size="xl" class="w-full" />
            </UFormField>
            <UFormField label="Email" required :error="email && !emailOK ? 'Enter a full email address' : undefined">
              <UInput v-model="email" type="email" autocomplete="email" autocapitalize="off" spellcheck="false" size="xl" class="w-full" />
            </UFormField>
            <UFormField label="Phone" hint="Optional">
              <UInput v-model="phone" type="tel" autocomplete="tel" size="xl" class="w-full" />
            </UFormField>
            <UFormField label="Password" required help="At least 8 characters">
              <UInput v-model="password" type="password" autocomplete="new-password" size="xl" class="w-full" />
            </UFormField>
          </template>

          <template v-else-if="step === 'availability'">
            <p class="-mt-3 text-sm text-muted">Deliveries run {{ Program.deliveryWindow }}, with pickup at {{ Program.pickupTime }}. You can change this later.</p>
            <AvailabilityEditor v-model:days="days" v-model:note="availabilityNote" />
          </template>

          <ol v-else class="flex flex-col gap-4">
            <li v-for="(item, i) in readyItems" :key="item.title" class="flex gap-3">
              <span class="mt-0.5 w-4 shrink-0 text-sm font-semibold tabular-nums text-muted">{{ i + 1 }}.</span>
              <div><p class="font-medium text-highlighted">{{ item.title }}</p><p class="text-sm text-muted">{{ item.detail }}</p></div>
            </li>
          </ol>
        </div>

        <div class="sticky bottom-0 mt-auto flex flex-col gap-3 bg-default pb-[max(1.5rem,env(safe-area-inset-bottom))] pt-3">
          <UAlert v-if="error" :title="error" color="error" variant="subtle" icon="i-lucide-circle-alert" />
          <BigButton type="submit" :loading="submitting" :disabled="!canContinue">{{ step === 'ready' ? 'Create account' : 'Continue' }}</BigButton>
        </div>
      </form>
    </template>
  </div>
</template>

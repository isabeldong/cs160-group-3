<script setup lang="ts">
import type { Role } from '~/utils/models'
// Sign-up: role → details → availability (volunteers) → how a shift works.
definePageMeta({ layout: 'bare', public: true })
useHead({ title: 'Create account' })

type Step = 'role' | 'details' | 'availability'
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

const steps = computed<Step[]>(() => (role.value === 'volunteer' ? ['role', 'details', 'availability'] : ['role', 'details']))
const isLast = computed(() => index.value === steps.value.length - 1)
const index = computed(() => Math.max(0, steps.value.indexOf(step.value)))
const emailOK = computed(() => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.value.trim()))
const canContinue = computed(() => step.value !== 'details' || (!!name.value.trim() && emailOK.value && password.value.length >= 8))
const roleItems = ROLES.map((r) => ({ value: r, label: roleInfo[r].title, description: r === 'volunteer' ? 'Deliver meals' : 'Manage routes and shifts' }))


const titles: Record<Step, string> = { role: 'I am a…', details: 'Your details', availability: 'Availability' }

function back() {
  error.value = null
  if (index.value > 0) step.value = steps.value[index.value - 1]!
  else void navigateTo('/welcome')
}

async function next() {
  if (!canContinue.value) return
  error.value = null
  if (!isLast.value) {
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
      <h1 class="text-3xl text-highlighted">Check your email</h1>
      <p class="text-muted">Confirmation link sent to <span class="font-medium text-highlighted">{{ confirmationSentTo }}</span>.</p>
      <BigButton to="/sign-in" kind="secondary" icon="i-lucide-log-in" class="mt-4">Sign in</BigButton>
    </div>

    <template v-else>
      <div class="flex items-center justify-between">
        <UButton :icon="index > 0 ? 'i-lucide-chevron-left' : undefined" :label="index > 0 ? 'Back' : 'Cancel'" color="neutral" variant="ghost" class="-ml-2.5" @click="back" />
        <span class="text-xs text-muted">Step {{ index + 1 }} of {{ steps.length }}</span>
      </div>
      <UProgress :model-value="index + 1" :max="steps.length" size="xs" class="mt-1" />

      <form class="flex flex-1 flex-col" novalidate @submit.prevent="next">
        <div class="flex flex-col gap-5 py-8">
          <h1 class="text-3xl text-highlighted">{{ titles[step] }}</h1>

          <URadioGroup v-if="step === 'role'" v-model="role" :items="roleItems" variant="card" size="lg" />

          <template v-else-if="step === 'details'">
            <UFormField label="Full name" required>
              <UInput v-model="name" autocomplete="name" size="xl" class="w-full" />
            </UFormField>
            <UFormField label="Email" required :error="email && !emailOK ? 'Enter a full email address' : undefined">
              <UInput v-model="email" type="email" autocomplete="email" autocapitalize="off" spellcheck="false" size="xl" class="w-full" />
            </UFormField>
            <UFormField label="Phone" hint="Optional">
              <UInput v-model="phone" type="tel" autocomplete="tel" size="xl" class="w-full" />
            </UFormField>
            <UFormField label="Password" required hint="8+ characters">
              <UInput v-model="password" type="password" autocomplete="new-password" size="xl" class="w-full" />
            </UFormField>
          </template>

          <template v-else-if="step === 'availability'">
            <AvailabilityEditor v-model:days="days" v-model:note="availabilityNote" />
          </template>

        </div>

        <div class="sticky bottom-0 mt-auto flex flex-col gap-3 bg-default pb-[max(1.5rem,env(safe-area-inset-bottom))] pt-3">
          <UAlert v-if="error" :title="error" color="error" variant="subtle" icon="i-lucide-circle-alert" />
          <BigButton type="submit" :icon="isLast ? 'i-lucide-user-plus' : 'i-lucide-arrow-right'" :loading="submitting" :disabled="!canContinue">{{ isLast ? 'Create account' : 'Continue' }}</BigButton>
        </div>
      </form>
    </template>
  </div>
</template>

<script setup lang="ts">
definePageMeta({ layout: 'bare', public: true })
useHead({ title: 'Sign in · Meals Helper' })

const store = useStore()
const email = ref('')
const password = ref('')
const error = ref<string | null>(null)
const busy = ref(false)

async function signIn() {
  if (!email.value || !password.value) return
  busy.value = true
  error.value = null
  try {
    await store.signIn(email.value, password.value)
  } catch (e) {
    error.value = friendlyMessage(e)
    busy.value = false
  }
}
</script>

<template>
  <div class="mx-auto flex min-h-dvh w-full max-w-sm flex-col px-6 pt-[max(1rem,env(safe-area-inset-top))]">
    <UButton to="/welcome" icon="i-lucide-chevron-left" label="Back" color="neutral" variant="ghost" class="-ml-2.5 self-start" />
    <form class="flex flex-col gap-5 pt-8" @submit.prevent="signIn">
      <div class="flex flex-col gap-1">
        <h1 class="text-2xl font-semibold text-highlighted">Sign in</h1>
        <p class="text-sm text-muted">Use the email and password you signed up with.</p>
      </div>
      <UFormField label="Email">
        <UInput v-model="email" type="email" autocomplete="email" autocapitalize="off" spellcheck="false" autofocus size="xl" class="w-full" />
      </UFormField>
      <UFormField label="Password">
        <UInput v-model="password" type="password" autocomplete="current-password" size="xl" class="w-full" />
      </UFormField>
      <UAlert v-if="error" :title="error" color="error" variant="subtle" icon="i-lucide-circle-alert" />
      <BigButton type="submit" :loading="busy" :disabled="!email || !password">Sign in</BigButton>
      <p class="text-sm text-muted">No account yet? <ULink to="/sign-up" class="font-medium text-primary">Create one</ULink></p>
    </form>
    <div class="mt-auto border-t border-default py-5 text-xs text-muted">
      <p class="mb-1 font-medium text-toned">Demo accounts (password <span class="font-mono">{{ DEMO.password }}</span>)</p>
      <p class="font-mono">{{ DEMO.volunteerEmail }} · volunteer</p>
      <p class="font-mono">{{ DEMO.coordinatorEmail }} · coordinator</p>
    </div>
  </div>
</template>

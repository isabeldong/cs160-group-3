<script setup lang="ts">
definePageMeta({ layout: 'bare', public: true })
useHead({ title: 'Sign in' })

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
    <form class="flex flex-col gap-4 pt-10" @submit.prevent="signIn">
      <h1 class="mb-2 text-3xl text-highlighted">Sign in</h1>
      <UFormField label="Email">
        <UInput v-model="email" type="email" autocomplete="email" autocapitalize="off" spellcheck="false" autofocus size="xl" class="w-full" />
      </UFormField>
      <UFormField label="Password">
        <UInput v-model="password" type="password" autocomplete="current-password" size="xl" class="w-full" />
      </UFormField>
      <UAlert v-if="error" :title="error" color="error" variant="subtle" icon="i-lucide-circle-alert" />
      <BigButton type="submit" icon="i-lucide-log-in" :loading="busy" :disabled="!email || !password" class="mt-2">Sign in</BigButton>
      <UButton to="/sign-up" label="Create account" color="neutral" variant="link" class="self-center" />
    </form>
    <dl class="mt-auto grid grid-cols-[auto_1fr] gap-x-3 border-t-2 border-default py-5 font-mono text-xs text-muted">
      <dt class="col-span-2 mb-1 font-sans font-semibold text-toned">Demo · password {{ DEMO.password }}</dt>
      <dt>Volunteer</dt><dd>{{ DEMO.volunteerEmail }}</dd>
      <dt>Coordinator</dt><dd>{{ DEMO.coordinatorEmail }}</dd>
    </dl>
  </div>
</template>

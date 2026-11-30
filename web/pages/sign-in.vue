<script setup lang="ts">
import { AlertCircle } from 'lucide-vue-next'
definePageMeta({ layout: 'bare', public: true })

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
  <div class="mx-auto flex min-h-dvh w-full max-w-md flex-col px-6">
    <PageHeader title="" back="/welcome" back-label="Welcome" />
    <form class="flex flex-col gap-5 pt-2" @submit.prevent="signIn">
      <div class="flex flex-col gap-1.5">
        <h1 class="text-[34px] font-bold">Welcome back</h1>
        <p class="text-muted">Sign in with the email you used to sign up.</p>
      </div>
      <div class="flex flex-col gap-2.5">
        <input v-model="email" type="email" autocomplete="email" autocapitalize="off" spellcheck="false" autofocus
          aria-label="Email" placeholder="you@example.org" class="field p-4 text-xl">
        <input v-model="password" type="password" autocomplete="current-password" aria-label="Password" placeholder="Password" class="field p-4 text-xl">
        <p v-if="error" class="flex items-center gap-1.5 text-[13px] text-danger"><AlertCircle class="size-4" />{{ error }}</p>
      </div>
      <BigButton type="submit" :loading="busy" :disabled="!email || !password">Sign in</BigButton>
      <div class="flex flex-col gap-1.5 pt-2 text-[13px]">
        <p class="font-semibold">Demo accounts</p>
        <p class="font-mono text-muted">{{ DEMO.volunteerEmail }} · volunteer<br>{{ DEMO.coordinatorEmail }} · coordinator<br>password: {{ DEMO.password }}</p>
      </div>
    </form>
  </div>
</template>

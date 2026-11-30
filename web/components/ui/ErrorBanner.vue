<script setup lang="ts">
import { AlertTriangle, X } from 'lucide-vue-next'
// Shows server errors (failed saves, lost connection) without blocking the screen.
const store = useStore()
let timer: ReturnType<typeof setTimeout> | undefined
watch(() => store.errorMessage, (m) => {
  clearTimeout(timer)
  if (m) timer = setTimeout(() => (store.errorMessage = null), 6000)
})
</script>
<template>
  <Transition enter-from-class="-translate-y-4 opacity-0" leave-to-class="-translate-y-4 opacity-0" enter-active-class="transition" leave-active-class="transition">
    <button v-if="store.errorMessage" type="button" role="alert"
      class="fixed inset-x-4 top-[max(1rem,env(safe-area-inset-top))] z-[60] mx-auto flex max-w-lg items-start gap-2.5 rounded-2xl bg-danger p-3.5 text-left text-white shadow-lg"
      @click="store.errorMessage = null">
      <AlertTriangle class="mt-0.5 size-5 shrink-0" />
      <span class="flex-1 text-[15px] font-medium">{{ store.errorMessage }}</span>
      <X class="mt-0.5 size-4 shrink-0" :stroke-width="3" />
    </button>
  </Transition>
</template>

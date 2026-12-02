<script setup lang="ts">
// Always-visible save state for coordinators, so "did that save?" never needs guessing.
const store = useStore()
const now = ref(Date.now())
let timer: ReturnType<typeof setInterval> | undefined
onMounted(() => { timer = setInterval(() => (now.value = Date.now()), 15000) })
onBeforeUnmount(() => clearInterval(timer))
const state = computed(() => {
  if (store.pendingSaves > 0) return { icon: 'i-lucide-loader-circle', text: 'Saving…', cls: 'text-muted', spin: true }
  if (store.saveFailure) return { icon: 'i-lucide-cloud-off', text: 'Last change not saved', cls: 'text-error', spin: false }
  if (store.lastSavedAt) {
    const mins = Math.floor((now.value - +store.lastSavedAt) / 60000)
    return { icon: 'i-lucide-cloud-check', text: mins < 1 ? 'All changes saved' : `Saved ${timeOf(store.lastSavedAt)}`, cls: 'text-muted', spin: false }
  }
  return { icon: 'i-lucide-cloud', text: 'Up to date', cls: 'text-dimmed', spin: false }
})
</script>
<template>
  <p :class="['flex items-center gap-1.5 text-xs', state.cls]" role="status" aria-live="polite">
    <UIcon :name="state.icon" :class="['size-3.5 shrink-0', state.spin && 'animate-spin']" />{{ state.text }}
  </p>
</template>

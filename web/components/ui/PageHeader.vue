<script setup lang="ts">
// Page title for tab roots, or a compact bar with a Back button for detail pages.
const props = defineProps<{ title: string; back?: string | boolean; backLabel?: string }>()
const router = useRouter()
function goBack() {
  if (typeof props.back === 'string') {
    if (window.history.state?.back) router.back()
    else void router.push(props.back)
  }
}
useHead(() => ({ title: props.title ? `${props.title} · Meals Helper` : 'Meals Helper' }))
</script>
<template>
  <header v-if="back" class="sticky top-0 z-20 -mx-4 flex min-h-12 items-center gap-2 border-b border-default bg-default/90 px-2 pt-[env(safe-area-inset-top)] backdrop-blur md:mx-0 md:border-0 md:px-0 md:pt-6">
    <UButton icon="i-lucide-chevron-left" :label="backLabel ?? 'Back'" color="neutral" variant="ghost" @click="goBack" />
    <span class="min-w-0 flex-1 truncate text-sm font-medium text-muted md:hidden">{{ title }}</span>
    <div class="ml-auto flex items-center gap-1 pr-2"><slot name="trailing" /></div>
  </header>
  <header v-else class="flex items-center justify-between gap-3 pt-[max(1.25rem,env(safe-area-inset-top))] md:pt-8">
    <h1 class="text-xl font-semibold text-highlighted">{{ title }}</h1>
    <div class="flex items-center gap-2"><slot name="trailing" /></div>
  </header>
</template>

<script setup lang="ts">
import { ChevronLeft } from 'lucide-vue-next'
// Navigation bar: a large title for tab roots, or an inline title with a Back button.
const props = defineProps<{ title: string; back?: string | boolean; backLabel?: string }>()
const router = useRouter()
function goBack() {
  if (typeof props.back === 'string') {
    if (window.history.state?.back) router.back()
    else void router.push(props.back)
  }
}
useHead(() => ({ title: `${props.title} · Meals Helper` }))
</script>
<template>
  <header v-if="back" class="sticky top-0 z-20 -mx-4 mb-2 flex min-h-12 items-center gap-2 bg-surface/85 px-2 pt-[env(safe-area-inset-top)] backdrop-blur-md">
    <button type="button" class="flex items-center text-[17px] text-accent" @click="goBack">
      <ChevronLeft class="size-7" :stroke-width="2.25" /><span>{{ backLabel ?? 'Back' }}</span>
    </button>
    <h1 class="pointer-events-none absolute inset-x-24 truncate text-center text-[17px] font-semibold">{{ title }}</h1>
    <div class="ml-auto flex items-center gap-1 pr-2"><slot name="trailing" /></div>
  </header>
  <header v-else class="flex items-end justify-between gap-3 pb-2 pt-[max(1.25rem,env(safe-area-inset-top))] md:pt-8">
    <h1 class="text-[34px] font-bold leading-tight">{{ title }}</h1>
    <div class="flex items-center gap-1 pb-1"><slot name="trailing" /></div>
  </header>
</template>

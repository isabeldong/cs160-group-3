<script setup lang="ts">
import type { Tone } from '~/utils/labels'
// A count that opens the page where it can be dealt with.
const props = defineProps<{ value: string; label: string; icon?: string; tone: Tone; to: string }>()
const alert = computed(() => props.value !== '0')
</script>
<template>
  <!-- Phones: one compact row. Wider: number and arrow on top, label below. -->
  <NuxtLink :to="to" class="panel tappable grid grid-cols-[auto_1fr_auto] items-center gap-x-3 px-4 py-2.5 sm:grid-cols-[1fr_auto] sm:items-start sm:gap-y-1 sm:p-4">
    <span :class="['font-serif text-2xl font-semibold tabular-nums sm:text-3xl', alert ? toneText[tone] : 'text-highlighted']">{{ value }}</span>
    <span class="flex items-center gap-1.5 text-sm text-muted sm:order-last sm:col-span-2"><UIcon v-if="icon" :name="icon" class="size-4 shrink-0" />{{ label }}</span>
    <UIcon name="i-lucide-arrow-up-right" class="size-4 text-dimmed" />
  </NuxtLink>
</template>

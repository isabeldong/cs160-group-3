<script setup lang="ts">
import type { Tone } from '~/utils/labels'
// A number with a label. With `to` it's a card you can open; without, it's plain text.
const props = defineProps<{ value: string; label: string; icon?: string; tone: Tone; to?: string }>()
const alert = computed(() => props.value !== '0' && !props.value.includes('/'))
</script>
<template>
  <NuxtLink v-if="to" :to="to" class="panel tappable flex flex-col gap-1 p-4">
    <span class="flex items-start justify-between">
      <span :class="['font-serif text-3xl font-semibold tabular-nums', alert ? toneText[tone] : 'text-highlighted']">{{ value }}</span>
      <UIcon name="i-lucide-arrow-up-right" class="size-4 text-dimmed" />
    </span>
    <span class="text-sm text-muted">{{ label }}</span>
  </NuxtLink>
  <div v-else class="flex flex-col gap-1 px-1 py-4">
    <span class="font-serif text-3xl font-semibold tabular-nums text-highlighted">{{ value }}</span>
    <span class="text-sm text-muted">{{ label }}</span>
  </div>
</template>

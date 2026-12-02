<script setup lang="ts">
import type { Tone } from '~/utils/labels'
const props = defineProps<{ value: string; label: string; icon?: string; tone: Tone; to?: string }>()
const NuxtLink = resolveComponent('NuxtLink')
const alert = computed(() => props.value !== '0' && !props.value.includes('/'))
</script>
<template>
  <component :is="to ? NuxtLink : 'div'" :to="to" class="panel flex flex-col gap-1 p-4 transition-colors hover:border-accented">
    <span :class="['font-serif text-3xl font-bold tabular-nums', alert ? toneText[tone] : 'text-highlighted']">{{ value }}</span>
    <span class="text-sm text-muted">{{ label }}</span>
  </component>
</template>

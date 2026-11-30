<script setup lang="ts">
import type { DeliveryReport } from '~/utils/models'
import { isDelivered } from '~/utils/models'
const props = withDefaults(defineProps<{ number: number; report?: DeliveryReport | null; size?: number }>(), { size: 32, report: null })
const delivered = computed(() => !!props.report && isDelivered(props.report.outcome))
</script>
<template>
  <span :class="['inline-flex shrink-0 items-center justify-center rounded-full text-sm font-semibold tabular-nums',
    !report ? 'border border-default bg-card text-highlighted' : delivered ? 'bg-success text-inverted' : 'bg-warning text-inverted']"
    :style="{ width: `${size}px`, height: `${size}px` }">
    <UIcon v-if="report" :name="delivered ? 'i-lucide-check' : 'i-lucide-undo-2'" class="size-4" />
    <template v-else>{{ number }}</template>
  </span>
</template>

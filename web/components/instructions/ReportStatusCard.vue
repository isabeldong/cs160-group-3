<script setup lang="ts">
import type { DeliveryReport } from '~/utils/models'
import { isDelivered } from '~/utils/models'
defineProps<{ report: DeliveryReport }>()
const tints = { accent: 'bg-accent/10', attention: 'bg-attention/10', confirmed: 'bg-confirmed/10', danger: 'bg-danger/10', pending: 'bg-pending/10', muted: 'bg-muted/10' } as const
</script>
<template>
  <div :class="['flex items-start gap-3 rounded-card p-3.5', tints[outcomeInfo[report.outcome].tone]]">
    <IconBadge :icon="outcomeInfo[report.outcome].icon" :tone="outcomeInfo[report.outcome].tone" :size="40" />
    <div class="flex flex-col gap-0.5">
      <p class="font-semibold">{{ outcomeInfo[report.outcome].title }}</p>
      <p class="text-[15px] text-muted">Recorded {{ stamp(report.timestamp) }}</p>
      <p v-if="report.note" class="text-[15px]">{{ report.note }}</p>
      <p v-if="!isDelivered(report.outcome)" class="text-[13px] text-attention">This stop stays on your list to come back to.</p>
    </div>
  </div>
</template>

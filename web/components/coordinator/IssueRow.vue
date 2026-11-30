<script setup lang="ts">
import type { DeliveryReport } from '~/utils/models'
defineProps<{ report: DeliveryReport }>()
const store = useStore()
</script>
<template>
  <div class="flex min-w-0 flex-1 items-start gap-3">
    <UIcon :name="outcomeInfo[report.outcome].icon" :class="['mt-0.5 size-5 shrink-0', toneText[outcomeInfo[report.outcome].tone]]" />
    <div class="flex min-w-0 flex-col gap-0.5">
      <p class="font-semibold">{{ store.recipient(report.recipientID) ? displayName(store.recipient(report.recipientID)!) : '' }} · {{ outcomeInfo[report.outcome].title }}</p>
      <p class="text-xs text-muted">{{ store.person(report.volunteerID) ? shortName(store.person(report.volunteerID)!.name) : '' }} · {{ dayTitle(report.timestamp) }} at {{ timeOf(report.timestamp) }}</p>
      <p v-if="report.note" class="line-clamp-2 text-sm">{{ report.note }}</p>
    </div>
  </div>
</template>

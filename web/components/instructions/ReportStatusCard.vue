<script setup lang="ts">
import type { DeliveryReport } from '~/utils/models'
import { isDelivered } from '~/utils/models'
defineProps<{ report: DeliveryReport }>()
</script>
<template>
  <div class="panel flex items-start gap-3 p-3.5">
    <UIcon :name="outcomeInfo[report.outcome].icon" :class="['mt-0.5 size-5 shrink-0', toneText[outcomeInfo[report.outcome].tone]]" />
    <div class="flex flex-col gap-0.5">
      <p class="font-semibold">{{ outcomeInfo[report.outcome].title }}</p>
      <p class="text-sm text-muted">{{ stamp(report.timestamp) }}</p>
      <p v-if="report.note" class="text-sm">{{ report.note }}</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { AlertTriangle, ChevronRight } from 'lucide-vue-next'
import type { DeliveryReport, Recipient } from '~/utils/models'
import { isDelivered } from '~/utils/models'
defineProps<{ number: number; recipient: Recipient; report: DeliveryReport | null; isNext: boolean; to: string }>()
</script>
<template>
  <NuxtLink :to="to"
    :class="['flex items-start gap-3.5 rounded-card border-2 bg-card p-3.5 transition active:scale-[0.99]', isNext ? 'border-accent/50' : 'border-transparent', report && isDelivered(report.outcome) ? 'opacity-70' : '']">
    <StopNumber :number="number" :report="report" />
    <div class="flex min-w-0 flex-1 flex-col gap-1">
      <div class="flex items-center gap-2"><span class="font-semibold">{{ displayName(recipient) }}</span><Pill v-if="isNext" text="Next" tone="accent" /></div>
      <p class="text-[15px] text-muted">{{ fullAddress(recipient) }}</p>
      <p v-if="report" :class="['flex items-center gap-1.5 text-[15px] font-medium', toneText[outcomeInfo[report.outcome].tone]]">
        <component :is="outcomeInfo[report.outcome].icon" class="size-4" />{{ outcomeInfo[report.outcome].title }} · {{ timeOf(report.timestamp) }}
      </p>
      <p v-else-if="needsReview(recipient)" class="flex items-center gap-1.5 text-[15px] font-medium text-attention">
        <AlertTriangle class="size-4 shrink-0" />Notes disagree — check before you go
      </p>
      <p v-else-if="headline(recipient)" class="line-clamp-2 text-[15px]">{{ headline(recipient) }}</p>
    </div>
    <ChevronRight class="mt-2.5 size-5 shrink-0 text-faint" />
  </NuxtLink>
</template>

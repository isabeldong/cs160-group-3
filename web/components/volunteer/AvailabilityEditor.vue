<script setup lang="ts">
import type { DayAvailability } from '~/utils/models'
// Day-by-day availability with per-day notes, shared by sign-up and the Shifts tab.
const days = defineModel<DayAvailability[]>('days', { required: true })
const note = defineModel<string>('note', { required: true })
</script>
<template>
  <div class="flex flex-col gap-4">
    <div class="divide-y divide-default overflow-hidden panel">
      <div v-for="day in days" :key="day.weekday" class="flex flex-col gap-2 px-4 py-2.5">
        <Toggle v-model="day.isAvailable"><span class="font-medium">{{ weekdayName(day.weekday) }}</span></Toggle>
        <UInput v-if="day.isAvailable" v-model="day.note" :aria-label="`${weekdayName(day.weekday)} note`" placeholder="Note (optional) — e.g. after 10:30" class="w-full" />
      </div>
    </div>
    <label class="flex flex-col gap-1.5">
      <span class="label">Changes coming up</span>
      <UTextarea v-model="note" :rows="2" placeholder="e.g. Away Dec 20 – Jan 3" autoresize class="w-full" />
    </label>
  </div>
</template>

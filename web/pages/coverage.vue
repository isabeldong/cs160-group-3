<script setup lang="ts">
import type { Shift } from '~/utils/models'
import { coverage } from '~/utils/models'
definePageMeta({ role: 'coordinator' })
const store = useStore()
const horizon = ref(7)
const assigning = ref<string | null>(null)
const attention = computed(() => store.shiftsNeedingAttention(horizon.value))
const days = computed(() => {
  const seen = new Map<number, Date>()
  for (const s of store.upcomingShifts(horizon.value)) seen.set(startOfDay(s.date).getTime(), s.date)
  return [...seen.entries()].sort(([a], [b]) => a - b).map(([, d]) => d)
})
const shortDate = (d: Date) => `${weekdayAbbrev(d)}, ${monthDay(d)}`
const dayLabel = (d: Date) => (['Today', 'Tomorrow'].includes(dayTitle(d)) ? `${dayTitle(d)} · ${shortDate(d)}` : shortDate(d))
const who = (s: Shift) => store.person(s.volunteerID)?.name ?? store.person(s.claimantID)?.name ?? 'Open'
const whoTone = (s: Shift) => (s.volunteerID ? '' : s.claimantID ? 'text-info' : 'text-error')
const dots = { covered: 'bg-success', swapRequested: 'bg-warning', awaitingApproval: 'bg-info', open: 'bg-error' } as const
useHead({ title: 'Coverage' })
</script>

<template>
  <div class="flex flex-col gap-4">
    <PageHeader title="Coverage" />
    <Segmented v-model="horizon" label="Range" :options="[{ value: 7, label: 'Next 7 days' }, { value: 14, label: 'Next 14 days' }]" />

    <SectionTitle title="Needs attention" icon="i-lucide-bell-ring" :trailing="attention.length ? String(attention.length) : null" />
    <AppCard v-if="!attention.length">
      <p class="flex items-center gap-2 font-semibold text-success"><UIcon name="i-lucide-circle-check" class="size-5" />Every route is covered.</p>
    </AppCard>
    <div class="grid gap-4 lg:grid-cols-2">
      <AttentionCard v-for="shift in attention" :key="shift.id" :shift="shift" @assign="assigning = shift.id" />
    </div>

    <SectionTitle title="Schedule" icon="i-lucide-calendar-days" />
    <div class="grid gap-3 lg:grid-cols-2">
      <AppCard v-for="d in days" :key="d.getTime()" tight>
        <p class="text-sm font-semibold">{{ dayLabel(d) }}</p>
        <button v-for="shift in store.shiftsOn(d)" :key="shift.id" type="button" class="tappable -mx-2 flex items-center gap-2.5 rounded-md px-2 py-0.5 text-left" @click="assigning = shift.id">
          <span :class="['size-2.5 shrink-0 rounded-full', dots[coverage(shift)]]" />
          <span class="w-16 shrink-0 text-sm font-semibold">{{ store.route(shift.routeID) ? routeName(store.route(shift.routeID)!) : '' }}</span>
          <span :class="['flex-1 truncate text-sm', whoTone(shift)]">{{ who(shift) }}</span>
          <UIcon :name="coverageInfo[coverage(shift)].icon" v-if="coverage(shift) !== 'covered'" :class="['size-4', toneText[coverageInfo[coverage(shift)].tone]]" />
          <UIcon name="i-lucide-chevron-right" class="size-4 text-dimmed" />
        </button>
      </AppCard>
    </div>

    <AssignVolunteerSheet v-if="assigning" :shift-id="assigning" @close="assigning = null" />
  </div>
</template>

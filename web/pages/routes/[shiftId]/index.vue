<script setup lang="ts">
import { coverage } from '~/utils/models'
// One route on one day, from the coordinator's side: who's on it, the 9:30 pickup
// walkthrough (bags to load, check-in, paper sheet), and each stop's progress.
definePageMeta({ role: 'coordinator' })
const store = useStore()
const shiftId = useRoute().params.shiftId as string
const shift = computed(() => store.shift(shiftId))
const route = computed(() => store.route(shift.value?.routeID))
const volunteer = computed(() => store.person(shift.value?.volunteerID))
const stops = computed(() => (route.value ? store.stops(route.value) : []))
const assigning = ref(false)
const bags = computed(() => {
  const totals = new Map<string, number>()
  for (const r of stops.value) totals.set(r.mealType, (totals.get(r.mealType) ?? 0) + r.mealCount)
  return [...totals.entries()].map(([type, n]) => `${n} ${type.toLowerCase()}`).join(' · ')
})
const report = (id: string) => (shift.value ? store.latestReport(shift.value.id, id) : null)
useHead(() => ({ title: route.value && shift.value ? `${routeName(route.value)} · ${monthDay(shift.value.date)}` : 'Route' }))
</script>

<template>
  <div v-if="shift && route" class="flex flex-col gap-5">
    <PageHeader :title="routeTitle(route)" back="/overview" back-label="Overview">
      <template #trailing>
        <UButton :to="`/routes/${shift.id}/sheet`" icon="i-lucide-printer" label="Route sheet" color="neutral" variant="outline" size="sm" />
      </template>
    </PageHeader>

    <div>
      <h1 class="text-xl font-semibold text-highlighted">{{ routeTitle(route) }}</h1>
      <p class="text-sm text-muted">{{ longDay(shift.date) }} · Pickup {{ Program.pickupTime }} · {{ stops.length }} stops · ~{{ route.estimatedMinutes }} min</p>
    </div>

    <div class="panel divide-y divide-default">
      <div class="flex flex-wrap items-center gap-3 px-4 py-3">
        <template v-if="volunteer">
          <Avatar :initials="initials(volunteer.name)" :size="36" />
          <div class="min-w-0 flex-1">
            <p class="flex items-center gap-1.5 font-medium text-highlighted">{{ volunteer.name }}<PersonNoteIcon :person="volunteer" /></p>
            <p class="text-sm text-muted">{{ volunteer.phone || 'No phone' }}</p>
          </div>
          <UButton v-if="phoneLink(volunteer.phone)" :to="phoneLink(volunteer.phone)!" icon="i-lucide-phone" label="Call" color="neutral" variant="outline" size="sm" />
        </template>
        <p v-else class="flex-1 font-medium text-error">No volunteer assigned</p>
        <UButton icon="i-lucide-user-plus" :label="shift.volunteerID ? 'Change' : 'Assign'" color="neutral" variant="outline" size="sm" @click="assigning = true" />
      </div>
      <div class="flex flex-wrap items-center gap-3 px-4 py-3">
        <Pill :text="coverageInfo[coverage(shift)].title" :icon="coverageInfo[coverage(shift)].icon" :tone="coverageInfo[coverage(shift)].tone" />
        <span class="flex-1 text-sm text-muted">
          <template v-if="shift.completedAt">Finished at {{ timeOf(shift.completedAt) }}</template>
          <template v-else-if="shift.checkedInAt">Checked in at {{ timeOf(shift.checkedInAt) }}</template>
          <template v-else>Not checked in yet</template>
        </span>
        <UButton v-if="volunteer && isToday(shift.date) && !shift.completedAt"
          :label="shift.checkedInAt ? 'Undo check-in' : 'Mark checked in'" :icon="shift.checkedInAt ? undefined : 'i-lucide-circle-check'"
          :variant="shift.checkedInAt ? 'ghost' : 'outline'" color="neutral" size="sm" @click="store.setCheckedIn(shift.id, !shift.checkedInAt)" />
      </div>
      <p class="px-4 py-3 text-sm"><span class="text-muted">Bags to load:</span> {{ bags || 'none' }}</p>
    </div>

    <section class="flex flex-col gap-2">
      <div class="flex items-baseline justify-between">
        <h2 class="flex items-center gap-1.5 text-sm font-semibold text-highlighted"><UIcon name="i-lucide-map-pin" class="size-4 text-muted" />Stops in order</h2>
        <span class="text-sm text-muted">{{ store.deliveredCount(shift.id) }} of {{ stops.length }} delivered</span>
      </div>
      <div class="panel divide-y divide-default">
        <NuxtLink v-for="(stop, i) in stops" :key="stop.id" :to="`/recipients/${stop.id}`" class="flex items-start gap-3 px-4 py-3 tappable">
          <StopNumber :number="i + 1" :report="report(stop.id)" :size="28" />
          <div class="min-w-0 flex-1">
            <p class="font-medium text-highlighted">{{ displayName(stop) }} <span class="font-normal text-muted">· {{ stop.mealType }} × {{ stop.mealCount }}</span></p>
            <p class="text-sm text-muted">{{ fullAddress(stop) }}</p>
            <p v-if="report(stop.id)" :class="['text-sm font-medium', toneText[outcomeInfo[report(stop.id)!.outcome].tone]]">
              {{ outcomeInfo[report(stop.id)!.outcome].title }} · {{ timeOf(report(stop.id)!.timestamp) }}
            </p>
            <p v-else-if="needsReview(stop)" class="flex items-center gap-1 text-sm text-warning"><UIcon name="i-lucide-triangle-alert" class="size-4" />Instructions need your review before this route</p>
            <p v-else-if="headline(stop)" class="line-clamp-1 text-sm">{{ headline(stop) }}</p>
          </div>
          <UIcon name="i-lucide-chevron-right" class="mt-1 size-4 text-dimmed" />
        </NuxtLink>
      </div>
    </section>

    <section v-if="shift.feedback" class="flex flex-col gap-2">
      <h2 class="flex items-center gap-1.5 text-sm font-semibold text-highlighted"><UIcon name="i-lucide-message-square-text" class="size-4 text-muted" />Volunteer feedback</h2>
      <AppCard>
        <p class="flex items-center gap-2 font-medium"><UIcon :name="ratingInfo[shift.feedback.rating].icon" class="size-5 text-primary" />{{ ratingInfo[shift.feedback.rating].title }}</p>
        <p v-if="shift.feedback.comment" class="text-sm">{{ shift.feedback.comment }}</p>
      </AppCard>
    </section>

    <AssignVolunteerSheet v-if="assigning" :shift-id="shift.id" @close="assigning = false" />
  </div>
  <div v-else>
    <PageHeader title="Route" back="/overview" back-label="Overview" />
    <EmptyState icon="i-lucide-map-pin-off" title="Route not found" />
  </div>
</template>

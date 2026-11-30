<script setup lang="ts">
import { coverage } from '~/utils/models'
// One route on one day, from the coordinator's side.
definePageMeta({ role: 'coordinator' })
const store = useStore()
const shiftId = useRoute().params.shiftId as string
const shift = computed(() => store.shift(shiftId))
const route = computed(() => store.route(shift.value?.routeID))
const volunteer = computed(() => store.person(shift.value?.volunteerID))
const assigning = ref(false)
</script>

<template>
  <div v-if="shift && route" class="flex flex-col gap-5">
    <PageHeader :title="routeTitle(route)" back="/overview" back-label="Overview" />

    <div class="divide-y divide-default overflow-hidden panel">
      <div class="flex flex-col items-start gap-2 px-4 py-3">
        <p class="text-sm text-muted">{{ longDay(shift.date) }}</p>
        <Pill :text="coverageInfo[coverage(shift)].title" :icon="coverageInfo[coverage(shift)].icon" :tone="coverageInfo[coverage(shift)].tone" />
      </div>
      <div class="flex items-center gap-3 px-4 py-3">
        <template v-if="volunteer">
          <Avatar :initials="initials(volunteer.name)" :size="36" />
          <div class="flex-1"><p class="font-semibold">{{ volunteer.name }}</p><p v-if="shift.checkedInAt" class="text-xs text-muted">Checked in at {{ timeOf(shift.checkedInAt) }}</p></div>
          <IconButton icon="i-lucide-phone" :label="`Call ${volunteer.name}`" :href="phoneLink(volunteer.phone)" />
        </template>
        <p v-else class="text-error">No volunteer assigned</p>
      </div>
      <div class="px-4 py-3">
        <UButton icon="i-lucide-user-plus" :label="shift.volunteerID ? 'Change volunteer' : 'Assign a volunteer'" color="neutral" variant="outline" @click="assigning = true" />
      </div>
    </div>

    <section class="flex flex-col gap-1.5">
      <h2 class="eyebrow px-1">Stops in order</h2>
      <div class="divide-y divide-default overflow-hidden panel">
        <NuxtLink v-for="(stop, i) in store.stops(route)" :key="stop.id" :to="`/recipients/${stop.id}`" class="flex items-center gap-3 px-4 py-3">
          <StopNumber :number="i + 1" :report="store.latestReport(shift.id, stop.id)" :size="30" />
          <div class="min-w-0 flex-1">
            <p class="font-semibold">{{ displayName(stop) }}</p>
            <p class="text-sm text-muted">{{ fullAddress(stop) }}</p>
            <p v-if="store.latestReport(shift.id, stop.id)" :class="['text-xs font-medium', toneText[outcomeInfo[store.latestReport(shift.id, stop.id)!.outcome].tone]]">
              {{ outcomeInfo[store.latestReport(shift.id, stop.id)!.outcome].title }} · {{ timeOf(store.latestReport(shift.id, stop.id)!.timestamp) }}
            </p>
          </div>
          <UIcon name="i-lucide-triangle-alert" v-if="needsReview(stop)" class="size-5 text-warning" />
          <UIcon name="i-lucide-chevron-right" class="size-5 text-dimmed" />
        </NuxtLink>
      </div>
    </section>

    <section v-if="shift.feedback" class="flex flex-col gap-1.5">
      <h2 class="eyebrow px-1">Volunteer feedback</h2>
      <AppCard>
        <p class="flex items-center gap-2"><UIcon :name="ratingInfo[shift.feedback.rating].icon" class="size-5 text-primary" />{{ ratingInfo[shift.feedback.rating].title }}</p>
        <p v-if="shift.feedback.comment">{{ shift.feedback.comment }}</p>
      </AppCard>
    </section>

    <AssignVolunteerSheet v-if="assigning" :shift-id="shift.id" @close="assigning = false" />
  </div>
</template>

<script setup lang="ts">
import { isDelivered } from '~/utils/models'
definePageMeta({ role: 'volunteer' })

const store = useStore()
const mode = ref<'list' | 'map'>('list')
const showFeedback = ref(false)

const me = computed(() => store.currentUser!)
const shift = computed(() => store.todayShift(me.value.id))
const route = computed(() => store.route(shift.value?.routeID))
const stops = computed(() => (route.value ? store.stops(route.value) : []))
const report = (id: string) => (shift.value ? store.latestReport(shift.value.id, id) : null)
const delivered = computed(() => (shift.value ? store.deliveredCount(shift.value.id) : 0))
const attempted = computed(() => (shift.value ? store.attemptedCount(shift.value.id) : 0))
const nextStopID = computed(() => stops.value.find((s) => !report(s.id))?.id ?? null)
const revisit = computed(() => stops.value.filter((s) => { const r = report(s.id); return r && !isDelivered(r.outcome) }))
const nextShift = computed(() => store.upcomingShiftsFor(me.value.id)[0] ?? null)
const coordinatorName = computed(() => store.coordinator ? firstName(store.coordinator.name) : 'your coordinator')
</script>

<template>
  <div class="flex flex-col gap-4">
    <PageHeader title="Today">
      <template #trailing>
        <IconButton v-if="phoneLink(store.coordinator?.phone)" icon="i-lucide-phone" label="Call coordinator" :href="phoneLink(store.coordinator?.phone)" />
      </template>
    </PageHeader>

    <template v-if="shift && route">
      <AppCard roomy>
        <div class="flex items-center gap-4">
          <div class="flex flex-1 flex-col gap-1.5">
            <p class="eyebrow">{{ longDay(shift.date) }}</p>
            <h2 class="text-lg font-semibold">{{ routeTitle(route) }}</h2>
            <p class="flex flex-wrap gap-3 text-sm text-muted">
              <span class="flex items-center gap-1"><UIcon name="i-lucide-clock" class="size-4" />{{ Program.pickupTime }}</span>
              <span class="flex items-center gap-1"><UIcon name="i-lucide-map-pin" class="size-4" />{{ stops.length }} stops</span>
            </p>
          </div>
          <ProgressRing :progress="stops.length ? delivered / stops.length : 0">
            <span class="text-xl font-semibold leading-none">{{ delivered }}</span><span class="text-xs text-muted">of {{ stops.length }}</span>
          </ProgressRing>
        </div>
        <p v-if="shift.checkedInAt" class="flex items-center gap-1.5 text-xs font-medium text-success">
          <UIcon name="i-lucide-circle-check" class="size-4" />Checked in at {{ timeOf(shift.checkedInAt) }} · Deliver {{ Program.deliveryWindow }}
        </p>
      </AppCard>

      <AppCard v-if="!shift.checkedInAt" roomy>
        <div class="flex items-start gap-3.5">
          <UIcon name="i-lucide-users" class="mt-0.5 size-5 shrink-0 text-warning" />
          <div>
            <p class="font-semibold">Check in at pickup</p>
            <p class="text-sm text-muted">Walk through today's route with {{ coordinatorName }} at the {{ Program.pickupSite }}. Ask about any stop that's unclear before you head out.</p>
          </div>
        </div>
        <BigButton icon="i-lucide-circle-check" @click="store.checkIn(shift.id)">I've checked in</BigButton>
      </AppCard>

      <Segmented v-model="mode" label="View" :options="[{ value: 'list', label: 'List' }, { value: 'map', label: 'Map' }]" />

      <div v-if="mode === 'list'" class="flex flex-col gap-2.5">
        <StopRow v-for="(stop, i) in stops" :key="stop.id" :number="i + 1" :recipient="stop" :report="report(stop.id)"
          :is-next="nextStopID === stop.id" :to="`/stop/${shift.id}/${stop.id}`" />
      </div>
      <RouteMap v-else :stops="stops" :shift-id="shift.id" />

      <AppCard v-if="revisit.length">
        <p class="flex items-center gap-2 font-semibold text-warning"><UIcon name="i-lucide-undo-2" class="size-5" />Come back to</p>
        <NuxtLink v-for="stop in revisit" :key="stop.id" :to="`/stop/${shift.id}/${stop.id}`" class="flex items-center">
          <span class="flex-1"><span class="block font-semibold">{{ displayName(stop) }}</span><span class="text-sm text-muted">{{ outcomeInfo[report(stop.id)!.outcome].title }}</span></span>
          <UIcon name="i-lucide-chevron-right" class="size-5 text-dimmed" />
        </NuxtLink>
      </AppCard>

      <AppCard v-if="shift.completedAt">
        <p class="flex items-center gap-2 font-semibold text-success"><UIcon name="i-lucide-heart" class="size-5 fill-current" />Route finished — thank you!</p>
        <p class="text-muted">Your notes went to {{ store.coordinator ? firstName(store.coordinator.name) : 'the coordinator' }}.</p>
      </AppCard>
      <BigButton v-else-if="attempted === stops.length" icon="i-lucide-flag" @click="showFeedback = true">Finish route</BigButton>
      <ShiftFeedbackSheet v-if="showFeedback" :shift-id="shift.id" @close="showFeedback = false" />
    </template>

    <template v-else>
      <EmptyState icon="i-lucide-sun" title="No route today" description="Enjoy your day! Your next shift is below." />
      <AppCard v-if="nextShift && store.route(nextShift.routeID)">
        <p class="eyebrow">Next shift</p>
        <p class="font-serif text-xl font-bold">{{ routeTitle(store.route(nextShift.routeID)!) }}</p>
        <p class="text-muted">{{ longDay(nextShift.date) }} · Pickup {{ Program.pickupTime }}</p>
      </AppCard>
    </template>
  </div>
</template>

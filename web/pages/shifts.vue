<script setup lang="ts">
import { CalendarClock, CheckCircle2, Hourglass } from 'lucide-vue-next'
import type { Shift } from '~/utils/models'
import { coverage } from '~/utils/models'
definePageMeta({ role: 'volunteer' })

const store = useStore()
const me = computed(() => store.currentUser!)
const mine = computed(() => store.upcomingShiftsFor(me.value.id))
const pending = computed(() => store.pendingClaims(me.value.id))
const open = computed(() => store.openShifts(me.value.id))
const selected = ref<string | null>(null)
const pickUp = ref<Shift | null>(null)
const pickUpTitle = computed(() => {
  const r = store.route(pickUp.value?.routeID)
  return r && pickUp.value ? `Take ${routeName(r)} on ${dayTitle(pickUp.value.date)}?` : ''
})
function confirmPickUp() {
  if (pickUp.value) store.claim(pickUp.value.id, me.value.id)
  pickUp.value = null
}
</script>

<template>
  <div class="flex flex-col gap-6">
    <PageHeader title="Shifts">
      <template #trailing>
        <NuxtLink to="/availability" class="flex items-center gap-1.5 rounded-full bg-accent/15 px-3 py-2 text-[15px] font-semibold text-accent">
          <CalendarClock class="size-4" />Availability
        </NuxtLink>
      </template>
    </PageHeader>

    <section class="flex flex-col gap-1.5">
      <h2 class="caption-title px-1">Your shifts</h2>
      <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
        <p v-if="!mine.length" class="px-4 py-3 text-muted">No upcoming shifts. Pick one up below.</p>
        <button v-for="shift in mine" :key="shift.id" type="button" class="flex w-full px-4 py-3 hover:bg-line/30" @click="selected = shift.id">
          <ShiftRow :shift="shift" :show-coverage="coverage(shift) !== 'covered'" />
        </button>
      </div>
      <p class="px-1 text-[13px] text-muted">Can't make it? Tap a shift to request a swap — other volunteers can pick it up.</p>
    </section>

    <section v-if="pending.length" class="flex flex-col gap-1.5">
      <h2 class="caption-title px-1">Waiting for coordinator</h2>
      <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
        <div v-for="shift in pending" :key="shift.id" class="flex flex-wrap items-center gap-2 px-4 py-3">
          <ShiftRow :shift="shift" />
          <Pill text="Pending" :icon="Hourglass" tone="pending" />
          <button type="button" class="text-[15px] font-medium text-danger" @click="store.withdrawClaim(shift.id)">Withdraw</button>
        </div>
      </div>
    </section>

    <section class="flex flex-col gap-1.5">
      <h2 class="caption-title px-1">Open shifts</h2>
      <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
        <p v-if="!open.length" class="px-4 py-3 text-muted">Every route is covered right now.</p>
        <div v-for="shift in open" :key="shift.id" class="flex flex-col gap-2.5 px-4 py-3">
          <ShiftRow :shift="shift" show-coverage />
          <p v-if="shift.swapRequest && store.person(shift.volunteerID)" class="text-[13px] text-muted">“{{ shift.swapRequest.reason }}” — {{ shortName(store.person(shift.volunteerID)!.name) }}</p>
          <div class="flex items-center">
            <span v-if="isAvailableOn(me, shift.date)" class="flex items-center gap-1 text-xs text-confirmed"><CheckCircle2 class="size-3.5" />You're usually free {{ weekdayLong(shift.date) }}s</span>
            <button type="button" class="ml-auto rounded-full bg-accent px-4 py-1.5 text-[15px] font-semibold text-white" @click="pickUp = shift">Pick up</button>
          </div>
        </div>
      </div>
    </section>

    <ShiftActionSheet v-if="selected" :shift-id="selected" @close="selected = null" />
    <ConfirmSheet v-if="pickUp" :title="pickUpTitle" confirm-label="Offer to take this shift"
      :message="`${store.coordinator ? firstName(store.coordinator.name) : 'The coordinator'} will confirm, and you'll get the same route and stop instructions.`"
      @close="pickUp = null" @confirm="confirmPickUp" />
  </div>
</template>

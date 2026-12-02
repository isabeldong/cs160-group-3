<script setup lang="ts">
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
useHead({ title: 'Shifts' })
</script>

<template>
  <div class="flex flex-col gap-6">
    <PageHeader title="Shifts">
      <template #trailing>
        <UButton to="/availability" icon="i-lucide-calendar-clock" label="Availability" color="neutral" variant="outline" />
      </template>
    </PageHeader>

    <section class="flex flex-col gap-1.5">
      <h2 class="eyebrow px-1 flex items-center gap-1.5"><UIcon name="i-lucide-calendar-check" class="size-3.5" />Your shifts</h2>
      <div class="divide-y divide-default overflow-hidden panel">
        <p v-if="!mine.length" class="px-4 py-3 text-muted">No upcoming shifts</p>
        <button v-for="shift in mine" :key="shift.id" type="button" class="flex w-full px-4 py-3 tappable" @click="selected = shift.id">
          <ShiftRow :shift="shift" :show-coverage="coverage(shift) !== 'covered'" />
        </button>
      </div>
    </section>

    <section v-if="pending.length" class="flex flex-col gap-1.5">
      <h2 class="eyebrow px-1 flex items-center gap-1.5"><UIcon name="i-lucide-hourglass" class="size-3.5" />Waiting for coordinator</h2>
      <div class="divide-y divide-default overflow-hidden panel">
        <div v-for="shift in pending" :key="shift.id" class="flex flex-wrap items-center gap-2 px-4 py-3">
          <ShiftRow :shift="shift" />
          <Pill text="Pending" icon="i-lucide-hourglass" tone="pending" />
          <UButton label="Withdraw" icon="i-lucide-undo-2" color="error" variant="ghost" size="sm" @click="store.withdrawClaim(shift.id)" />
        </div>
      </div>
    </section>

    <section class="flex flex-col gap-1.5">
      <h2 class="eyebrow px-1 flex items-center gap-1.5"><UIcon name="i-lucide-calendar-plus" class="size-3.5" />Open shifts</h2>
      <div class="divide-y divide-default overflow-hidden panel">
        <p v-if="!open.length" class="px-4 py-3 text-muted">None right now</p>
        <div v-for="shift in open" :key="shift.id" class="flex flex-col gap-2.5 px-4 py-3">
          <ShiftRow :shift="shift" show-coverage />
          <p v-if="shift.swapRequest && store.person(shift.volunteerID)" class="text-xs text-muted">“{{ shift.swapRequest.reason }}” — {{ shortName(store.person(shift.volunteerID)!.name) }}</p>
          <div class="flex items-center">
            <span v-if="isAvailableOn(me, shift.date)" class="flex items-center gap-1 text-xs text-success"><UIcon name="i-lucide-circle-check" class="size-3.5" />You're usually free {{ weekdayLong(shift.date) }}s</span>
            <UButton label="Pick up" icon="i-lucide-hand" class="ml-auto" @click="pickUp = shift" />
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

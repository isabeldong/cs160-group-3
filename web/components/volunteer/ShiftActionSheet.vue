<script setup lang="ts">
import { Hourglass, Info, Phone } from 'lucide-vue-next'
const props = defineProps<{ shiftId: string }>()
const emit = defineEmits<{ close: [] }>()
const store = useStore()
const shift = computed(() => store.shift(props.shiftId))
const route = computed(() => store.route(shift.value?.routeID))
const reason = ref('')
const offerAlternative = ref(false)
const alternative = ref(toDateInput(addDays(new Date(), 1)))
const coordinatorFirst = computed(() => store.coordinator ? firstName(store.coordinator.name) : 'the coordinator')

function requestSwap() {
  store.requestSwap(props.shiftId, reason.value.trim() || 'No reason given', offerAlternative.value ? fromDateInput(alternative.value) : null)
  emit('close')
}
function cancelSwap() {
  store.cancelSwap(props.shiftId)
  emit('close')
}
</script>
<template>
  <Sheet title="Shift" :cancel-label="null" action-label="Done" @close="emit('close')" @action="emit('close')">
    <div v-if="shift && route" class="flex flex-col gap-5 pt-1">
      <AppCard><ShiftRow :shift="shift" show-coverage /></AppCard>

      <section class="flex flex-col gap-1.5">
        <h3 class="caption-title px-1">Stops</h3>
        <div class="divide-y divide-line rounded-card bg-card">
          <div v-for="stop in store.stops(route)" :key="stop.id" class="flex justify-between gap-3 px-4 py-3">
            <span>{{ displayName(stop) }}</span><span class="text-right text-muted">{{ stop.address }}</span>
          </div>
        </div>
      </section>

      <section v-if="shift.swapRequest" class="flex flex-col gap-1.5">
        <h3 class="caption-title px-1">Swap requested {{ stamp(shift.swapRequest.requestedAt) }}</h3>
        <AppCard>
          <p>{{ shift.swapRequest.reason }}</p>
          <p v-if="store.person(shift.claimantID)" class="flex items-start gap-2 text-pending">
            <Hourglass class="mt-0.5 size-4 shrink-0" />{{ shortName(store.person(shift.claimantID)!.name) }} offered to cover — waiting for {{ coordinatorFirst }} to confirm.
          </p>
          <p v-else class="flex items-start gap-2 text-muted"><Info class="mt-0.5 size-4 shrink-0" />Posted to open shifts. You're still on this route until someone covers it.</p>
          <BigButton kind="danger" @click="cancelSwap">Cancel swap request</BigButton>
        </AppCard>
      </section>

      <section v-else-if="!isToday(shift.date)" class="flex flex-col gap-1.5">
        <h3 class="caption-title px-1">Request a swap</h3>
        <AppCard>
          <textarea v-model="reason" rows="2" class="field-inset resize-none" placeholder="Reason (shared with the coordinator)" />
          <Toggle v-model="offerAlternative">I could take another day instead</Toggle>
          <label v-if="offerAlternative" class="flex items-center justify-between gap-3">
            <span>Day</span><input v-model="alternative" type="date" :min="toDateInput(new Date())" class="field-inset w-auto">
          </label>
        </AppCard>
        <p class="px-1 text-[13px] text-muted">Other volunteers will see this shift in Open shifts. You stay on the route until the coordinator confirms who's covering.</p>
        <BigButton class="mt-2" @click="requestSwap">Request swap</BigButton>
      </section>

      <AppCard v-else>
        <p class="flex items-start gap-2"><Phone class="mt-0.5 size-4 shrink-0 text-accent" />This shift is today. Please call {{ coordinatorFirst }} if you can't make it.</p>
      </AppCard>
    </div>
  </Sheet>
</template>

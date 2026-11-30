<script setup lang="ts">
import { CheckCircle2, Clock } from 'lucide-vue-next'
import type { Person } from '~/utils/models'
const props = defineProps<{ shiftId: string }>()
const emit = defineEmits<{ close: [] }>()
const store = useStore()
const shift = computed(() => store.shift(props.shiftId))
const route = computed(() => store.route(shift.value?.routeID))
const busy = computed(() => new Set(shift.value ? store.shiftsOn(shift.value.date).filter((s) => s.id !== props.shiftId).map((s) => s.volunteerID).filter(Boolean) : []))
const sections = computed(() => {
  const s = shift.value
  if (!s) return []
  const vs = store.volunteers
  return [
    { title: `Available ${weekdayLong(s.date)}s`, people: vs.filter((p) => isAvailableOn(p, s.date) && !busy.value.has(p.id)) },
    { title: 'Not marked available', people: vs.filter((p) => !isAvailableOn(p, s.date) && !busy.value.has(p.id)) },
    { title: 'Already on another route that day', people: vs.filter((p) => busy.value.has(p.id)) },
  ].filter((x) => x.people.length)
})
function assign(p: Person | null) {
  store.assign(props.shiftId, p?.id ?? null)
  emit('close')
}
</script>
<template>
  <Sheet title="Assign volunteer" @close="emit('close')">
    <div v-if="shift && route" class="flex flex-col gap-5 pt-1">
      <AppCard>
        <div><p class="font-semibold">{{ routeTitle(route) }}</p><p class="text-muted">{{ longDay(shift.date) }} · Pickup {{ Program.pickupTime }}</p></div>
      </AppCard>
      <section v-for="sec in sections" :key="sec.title" class="flex flex-col gap-1.5">
        <h3 class="caption-title px-1">{{ sec.title }}</h3>
        <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
          <button v-for="p in sec.people" :key="p.id" type="button" class="flex w-full items-center gap-3 px-4 py-3 text-left hover:bg-line/30" @click="assign(p)">
            <Avatar :initials="initials(p.name)" :size="38" />
            <div class="flex flex-1 flex-col gap-0.5">
              <span class="font-semibold">{{ p.name }}</span>
              <span class="text-xs text-muted">{{ store.shiftCount(p.id, shift.date) }} shift{{ store.shiftCount(p.id, shift.date) === 1 ? '' : 's' }} this week</span>
              <span v-if="availabilityNoteOn(p, shift.date)" class="flex items-center gap-1 text-xs text-attention"><Clock class="size-3.5" />{{ availabilityNoteOn(p, shift.date) }}</span>
              <span v-if="p.availabilityNote" class="text-xs text-muted">{{ p.availabilityNote }}</span>
            </div>
            <CheckCircle2 v-if="shift.volunteerID === p.id" class="size-6 text-accent" />
            <Pill v-else-if="shift.claimantID === p.id" text="Offered" tone="pending" />
          </button>
        </div>
      </section>
      <BigButton v-if="shift.volunteerID" kind="danger" @click="assign(null)">Remove volunteer (mark as open)</BigButton>
    </div>
  </Sheet>
</template>

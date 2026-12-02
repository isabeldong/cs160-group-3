<script setup lang="ts">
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
const toast = useToast()
function assign(p: Person | null) {
  const s = shift.value, r = route.value
  if (!s || !r) return
  const previous = s.volunteerID
  store.assign(props.shiftId, p?.id ?? null)
  toast.add({
    title: p ? `${p.name} is on ${routeName(r)}, ${dayTitle(s.date)}` : `${routeName(r)} on ${dayTitle(s.date)} is now open`,
    description: p ? "It's on their Shifts list. Give them a call so they know." : 'Volunteers can now pick it up from Open shifts.',
    icon: 'i-lucide-circle-check', color: 'success',
    actions: [{ label: 'Undo', color: 'neutral', variant: 'outline', onClick: () => store.assign(props.shiftId, previous) }],
  })
  emit('close')
}
</script>
<template>
  <Sheet title="Assign volunteer" @close="emit('close')">
    <div v-if="shift && route" class="flex flex-col gap-5 pt-1">
      <div>
        <p class="font-medium text-highlighted">{{ routeTitle(route) }}</p>
        <p class="text-sm text-muted">{{ longDay(shift.date) }} · Pickup {{ Program.pickupTime }} · {{ route.stopIDs.length }} stops</p>
        <p v-if="store.person(shift.volunteerID)" class="text-sm text-muted">Currently: {{ store.person(shift.volunteerID)!.name }}</p>
      </div>
      <section v-for="sec in sections" :key="sec.title" class="flex flex-col gap-1.5">
        <h3 class="eyebrow px-1">{{ sec.title }}</h3>
        <div class="divide-y divide-default overflow-hidden panel">
          <div v-for="p in sec.people" :key="p.id" class="flex items-center gap-3 px-4 py-3">
            <Avatar :initials="initials(p.name)" :size="36" />
            <div class="flex min-w-0 flex-1 flex-col gap-0.5">
              <span class="font-medium text-highlighted">{{ p.name }}</span>
              <span class="text-xs text-muted">{{ p.phone || 'No phone on file' }} · {{ store.shiftCount(p.id, shift.date) }} shift{{ store.shiftCount(p.id, shift.date) === 1 ? '' : 's' }} this week</span>
              <span v-if="availabilityNoteOn(p, shift.date)" class="flex items-center gap-1 text-xs text-warning"><UIcon name="i-lucide-clock" class="size-3.5" />{{ availabilityNoteOn(p, shift.date) }}</span>
              <span v-if="p.availabilityNote" class="text-xs text-muted">{{ p.availabilityNote }}</span>
            </div>
            <UButton v-if="phoneLink(p.phone)" :to="phoneLink(p.phone)!" icon="i-lucide-phone" :aria-label="`Call ${p.name}`" color="neutral" variant="ghost" />
            <UBadge v-if="shift.volunteerID === p.id" label="Assigned" color="success" variant="subtle" class="ring-0" />
            <UButton v-else :label="shift.claimantID === p.id ? 'Approve offer' : 'Assign'" :icon="shift.claimantID === p.id ? 'i-lucide-check' : 'i-lucide-user-plus'" size="sm" :variant="shift.claimantID === p.id ? 'solid' : 'outline'" @click="assign(p)" />
          </div>
        </div>
      </section>
      <UButton v-if="shift.volunteerID" label="Remove volunteer and mark the route open" icon="i-lucide-user-minus" color="error" variant="ghost" class="self-start" @click="assign(null)" />
    </div>
  </Sheet>
</template>

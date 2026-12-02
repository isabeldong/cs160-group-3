<script setup lang="ts">
import type { Person, Shift } from '~/utils/models'
import { coverage } from '~/utils/models'
const props = defineProps<{ shift: Shift }>()
const emit = defineEmits<{ assign: [] }>()
const store = useStore()
const cov = computed(() => coverage(props.shift))
const claimant = computed(() => store.person(props.shift.claimantID))
const volunteer = computed(() => store.person(props.shift.volunteerID))
const free = computed(() => store.volunteers.filter((p) => isAvailableOn(p, props.shift.date) && !store.shiftsOn(props.shift.date).some((s) => s.volunteerID === p.id)))
const availableThatDay = (p: Person) => isAvailableOn(p, props.shift.date)
</script>
<template>
  <AppCard>
    <div class="flex flex-col items-start gap-1">
      <p class="font-semibold">{{ dayTitle(shift.date) }} · {{ store.route(shift.routeID) ? routeTitle(store.route(shift.routeID)!) : '' }}</p>
      <Pill :text="coverageInfo[cov].title" :icon="coverageInfo[cov].icon" :tone="coverageInfo[cov].tone" />
    </div>

    <template v-if="cov === 'awaitingApproval' && claimant">
      <p class="flex items-center gap-2.5 text-sm">
        <Avatar :initials="initials(claimant.name)" :size="32" tone="pending" />
        <span class="flex items-center gap-1.5"><span><strong>{{ shortName(claimant.name) }}</strong> offered to cover<template v-if="volunteer"> for {{ shortName(volunteer.name) }}</template></span><PersonNoteIcon :person="claimant" /></span>
      </p>
      <p :class="['flex items-center gap-1 text-xs', availableThatDay(claimant) ? 'text-success' : 'text-warning']">
        <UIcon :name="availableThatDay(claimant) ? 'i-lucide-circle-check' : 'i-lucide-circle-alert'" class="size-3.5" />
        {{ availableThatDay(claimant) ? 'Available' : 'Not usually available' }}
      </p>
    </template>
    <p v-else-if="cov === 'swapRequested' && volunteer" class="text-sm"><strong>{{ shortName(volunteer.name) }}</strong> asked to swap out.</p>

    <div v-if="shift.swapRequest && cov !== 'open'" class="flex flex-col gap-1">
      <p class="text-sm italic">“{{ shift.swapRequest.reason }}”</p>
      <p v-if="shift.swapRequest.preferredDate" class="flex items-center gap-1 text-xs text-muted"><UIcon name="i-lucide-arrow-left-right" class="size-3.5" />Could take {{ dayTitle(shift.swapRequest.preferredDate) }} instead</p>
    </div>

    <div v-if="cov === 'awaitingApproval'" class="flex gap-2.5">
      <BigButton kind="secondary" icon="i-lucide-x" @click="store.declineClaim(shift.id)">Decline</BigButton>
      <BigButton icon="i-lucide-check" @click="store.approveClaim(shift.id)">Confirm</BigButton>
    </div>
    <BigButton v-else-if="cov === 'swapRequested'" kind="secondary" icon="i-lucide-user-plus" @click="emit('assign')">Find a replacement</BigButton>
    <template v-else-if="cov === 'open'">
      <p class="flex items-center gap-1.5 text-sm text-muted"><UIcon name="i-lucide-users" class="size-4" />{{ free.length ? free.map((p) => firstName(p.name)).join(', ') : 'No one available' }}</p>
      <BigButton icon="i-lucide-user-plus" @click="emit('assign')">Assign a volunteer</BigButton>
    </template>
  </AppCard>
</template>

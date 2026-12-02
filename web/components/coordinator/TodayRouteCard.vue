<script setup lang="ts">
import type { Shift } from '~/utils/models'
const props = defineProps<{ shift: Shift }>()
const store = useStore()
const route = computed(() => store.route(props.shift.routeID))
const volunteer = computed(() => store.person(props.shift.volunteerID))
const delivered = computed(() => store.deliveredCount(props.shift.id))
const total = computed(() => route.value?.stopIDs.length ?? 0)
const issues = computed(() => store.reportsForShift(props.shift.id).filter(isOpenIssue).length)
const review = computed(() => (route.value ? store.stops(route.value).filter(needsReview).length : 0))
</script>
<template>
  <NuxtLink v-if="route" :to="`/routes/${shift.id}`" class="panel tappable flex flex-col gap-3 p-4">
    <div class="flex items-start gap-3">
      <div class="flex flex-1 flex-col gap-1">
        <p class="font-semibold">{{ routeTitle(route) }}</p>
        <p v-if="volunteer" class="flex items-center gap-1.5 text-sm"><Avatar :initials="initials(volunteer.name)" :size="22" />{{ volunteer.name }}<PersonNoteIcon :person="volunteer" /></p>
        <p v-else class="text-sm font-semibold text-error">No volunteer assigned</p>
      </div>
      <Pill v-if="shift.completedAt" text="Finished" icon="i-lucide-flag" tone="confirmed" />
      <Pill v-else-if="shift.checkedInAt" text="Out delivering" icon="i-lucide-car" tone="accent" />
      <Pill v-else text="Not checked in" icon="i-lucide-clock" />
    </div>
    <ProgressBar :value="delivered" :total="total" />
    <div class="flex items-center gap-3.5 text-xs">
      <span class="flex-1 text-muted">{{ delivered }} of {{ total }} delivered</span>
      <span v-if="issues" class="flex items-center gap-1 font-semibold text-warning"><UIcon name="i-lucide-message-square-warning" class="size-4" />{{ issues }}</span>
      <span v-if="review" class="flex items-center gap-1 font-semibold text-warning"><UIcon name="i-lucide-badge-check" class="size-4" />{{ review }} note{{ review === 1 ? '' : 's' }} to confirm</span>
    </div>
  </NuxtLink>
</template>

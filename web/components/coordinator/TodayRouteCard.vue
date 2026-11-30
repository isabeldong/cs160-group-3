<script setup lang="ts">
import { Car, BadgeCheck, Clock, Flag, MessageSquareWarning } from 'lucide-vue-next'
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
  <NuxtLink v-if="route" :to="`/routes/${shift.id}`" class="flex flex-col gap-3 rounded-card bg-card p-4 transition active:scale-[0.99]">
    <div class="flex items-start gap-3">
      <div class="flex flex-1 flex-col gap-1">
        <p class="font-semibold">{{ routeTitle(route) }}</p>
        <p v-if="volunteer" class="flex items-center gap-1.5 text-[15px]"><Avatar :initials="initials(volunteer.name)" :size="22" />{{ volunteer.name }}</p>
        <p v-else class="text-[15px] font-semibold text-danger">No volunteer assigned</p>
      </div>
      <Pill v-if="shift.completedAt" text="Finished" :icon="Flag" tone="confirmed" />
      <Pill v-else-if="shift.checkedInAt" text="Out delivering" :icon="Car" tone="accent" />
      <Pill v-else text="Not checked in" :icon="Clock" />
    </div>
    <ProgressBar :value="delivered" :total="total" />
    <div class="flex items-center gap-3.5 text-[13px]">
      <span class="flex-1 text-muted">{{ delivered }} of {{ total }} delivered</span>
      <span v-if="issues" class="flex items-center gap-1 font-semibold text-attention"><MessageSquareWarning class="size-4" />{{ issues }}</span>
      <span v-if="review" class="flex items-center gap-1 font-semibold text-attention"><BadgeCheck class="size-4" />{{ review }} to confirm</span>
    </div>
  </NuxtLink>
</template>

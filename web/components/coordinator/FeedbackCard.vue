<script setup lang="ts">
import type { Shift } from '~/utils/models'
const props = defineProps<{ shift: Shift }>()
const store = useStore()
const fb = computed(() => props.shift.feedback!)
</script>
<template>
  <AppCard>
    <div class="flex items-center gap-2.5">
      <IconBadge :icon="ratingInfo[fb.rating].icon" :tone="fb.rating === 'smooth' ? 'confirmed' : 'attention'" :size="34" />
      <div>
        <p class="text-[15px] font-semibold">{{ store.route(shift.routeID) ? routeTitle(store.route(shift.routeID)!) : '' }} · {{ ratingInfo[fb.rating].title }}</p>
        <p class="text-xs text-muted">{{ store.person(shift.volunteerID) ? shortName(store.person(shift.volunteerID)!.name) : '' }} · {{ stamp(fb.submittedAt) }}</p>
      </div>
    </div>
    <p v-if="fb.comment" class="text-[15px]">{{ fb.comment }}</p>
  </AppCard>
</template>

<script setup lang="ts">
import type { Shift } from '~/utils/models'
import { coverage } from '~/utils/models'
const props = defineProps<{ shift: Shift; showCoverage?: boolean }>()
const store = useStore()
const route = computed(() => store.route(props.shift.routeID))
const today = computed(() => isToday(props.shift.date))
</script>
<template>
  <div class="flex min-w-0 flex-1 items-center gap-3.5 text-left">
    <div :class="['flex size-[52px] shrink-0 flex-col items-center justify-center rounded-xl', today ? 'bg-accent text-white' : 'bg-accent/10']">
      <span :class="['text-[11px] font-bold uppercase', today ? '' : 'text-accent']">{{ weekdayAbbrev(shift.date) }}</span>
      <span class="text-[22px] font-bold leading-none">{{ shift.date.getDate() }}</span>
    </div>
    <div v-if="route" class="flex min-w-0 flex-col gap-0.5">
      <span class="font-semibold">{{ routeTitle(route) }}</span>
      <span class="text-[15px] text-muted">{{ dayTitle(shift.date) }} · Pickup {{ Program.pickupTime }} · {{ route.stopIDs.length }} stops · ~{{ route.estimatedMinutes }} min</span>
      <span v-if="showCoverage"><Pill :text="coverageInfo[coverage(shift)].title" :icon="coverageInfo[coverage(shift)].icon" :tone="coverageInfo[coverage(shift)].tone" /></span>
    </div>
  </div>
</template>

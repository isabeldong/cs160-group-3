<script setup lang="ts">
import { Check, Undo2 } from 'lucide-vue-next'
import type { DeliveryReport } from '~/utils/models'
import { isDelivered } from '~/utils/models'
const props = withDefaults(defineProps<{ number: number; report?: DeliveryReport | null; size?: number }>(), { size: 36, report: null })
const delivered = computed(() => !!props.report && isDelivered(props.report.outcome))
</script>
<template>
  <span :class="['inline-flex shrink-0 items-center justify-center rounded-full font-rounded font-bold text-white', !report ? 'bg-accent' : delivered ? 'bg-confirmed' : 'bg-attention']"
    :style="{ width: `${size}px`, height: `${size}px`, fontSize: `${size * 0.45}px` }">
    <template v-if="report">
      <Check v-if="delivered" :style="{ width: `${size * 0.5}px`, height: `${size * 0.5}px` }" :stroke-width="3.5" />
      <Undo2 v-else :style="{ width: `${size * 0.5}px`, height: `${size * 0.5}px` }" :stroke-width="3" />
    </template>
    <template v-else>{{ number }}</template>
  </span>
</template>

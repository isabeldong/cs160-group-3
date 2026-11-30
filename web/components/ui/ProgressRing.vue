<script setup lang="ts">
const props = withDefaults(defineProps<{ progress: number; size?: number; stroke?: number }>(), { size: 64, stroke: 8 })
const r = computed(() => (props.size - props.stroke) / 2)
const c = computed(() => 2 * Math.PI * r.value)
const offset = computed(() => c.value * (1 - Math.max(0.001, Math.min(props.progress, 1))))
</script>
<template>
  <div class="relative shrink-0" :style="{ width: `${size}px`, height: `${size}px` }">
    <svg :width="size" :height="size" class="-rotate-90">
      <circle :cx="size / 2" :cy="size / 2" :r="r" fill="none" class="stroke-accent/15" :stroke-width="stroke" />
      <circle :cx="size / 2" :cy="size / 2" :r="r" fill="none" class="stroke-accent transition-[stroke-dashoffset] duration-500" :stroke-width="stroke"
        stroke-linecap="round" :stroke-dasharray="c" :stroke-dashoffset="offset" />
    </svg>
    <div class="absolute inset-0 flex flex-col items-center justify-center"><slot /></div>
  </div>
</template>

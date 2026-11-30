<script setup lang="ts">
const props = defineProps<{ value: number; total: number }>()
const pct = computed(() => `${Math.min(100, (props.value / Math.max(props.total, 1)) * 100)}%`)
</script>
<template>
  <div class="h-1.5 w-full overflow-hidden rounded-full bg-line" role="progressbar" :aria-valuenow="value" :aria-valuemax="total">
    <div class="h-full rounded-full bg-confirmed transition-[width] duration-500" :style="{ width: pct }" />
  </div>
</template>

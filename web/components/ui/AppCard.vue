<script setup lang="ts">
defineProps<{ tight?: boolean; roomy?: boolean }>()
</script>
<template>
  <div :class="['flex w-full flex-col gap-3 rounded-card bg-card', tight ? 'p-3.5' : roomy ? 'p-[18px]' : 'p-4']">
    <slot />
  </div>
</template>

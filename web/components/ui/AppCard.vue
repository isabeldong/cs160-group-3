<script setup lang="ts">
defineProps<{ tight?: boolean; roomy?: boolean }>()
</script>
<template>
  <div :class="['panel flex w-full flex-col gap-3', tight ? 'p-3' : 'p-4']">
    <slot />
  </div>
</template>

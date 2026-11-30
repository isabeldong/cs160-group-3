<script setup lang="ts">
defineProps<{ value: number; total: number }>()
</script>
<template>
  <UProgress :model-value="value" :max="Math.max(total, 1)" color="success" size="sm" />
</template>

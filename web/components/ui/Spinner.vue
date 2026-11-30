<script setup lang="ts">
defineProps<{ size?: string }>()
</script>
<template><UIcon name="i-lucide-loader-circle" :class="['animate-spin text-muted', size ?? 'size-5']" aria-label="Loading" /></template>

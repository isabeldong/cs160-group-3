<script setup lang="ts">
defineProps<{ icon: string; label: string; href?: string | null }>()
</script>
<template>
  <UTooltip :text="label">
    <UButton :to="href ?? undefined" :icon="icon" :aria-label="label" color="neutral" variant="outline" size="lg" square />
  </UTooltip>
</template>

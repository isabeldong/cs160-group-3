<script setup lang="ts">
defineProps<{ title: string; trailing?: string | null }>()
</script>
<template>
  <div class="flex items-baseline justify-between pt-3">
    <h2 class="text-sm font-semibold text-highlighted">{{ title }}</h2>
    <span v-if="trailing" class="text-sm text-muted">{{ trailing }}</span>
  </div>
</template>

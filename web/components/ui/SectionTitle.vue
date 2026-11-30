<script setup lang="ts">
defineProps<{ title: string; trailing?: string | null }>()
</script>
<template>
  <div class="flex items-baseline justify-between px-1 pt-2">
    <h2 class="text-xl font-bold">{{ title }}</h2>
    <span v-if="trailing" class="text-[15px] text-muted">{{ trailing }}</span>
  </div>
</template>

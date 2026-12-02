<script setup lang="ts">
defineProps<{ title: string; icon?: string; trailing?: string | null }>()
</script>
<template>
  <div class="flex items-baseline justify-between pt-3">
    <h2 class="flex items-center gap-1.5 text-sm font-semibold text-highlighted">
      <UIcon v-if="icon" :name="icon" class="size-4 self-center text-muted" />{{ title }}
    </h2>
    <span v-if="trailing" class="text-sm text-muted">{{ trailing }}</span>
  </div>
</template>

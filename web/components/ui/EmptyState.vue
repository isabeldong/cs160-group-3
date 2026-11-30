<script setup lang="ts">
defineProps<{ icon: string; title: string; description?: string }>()
</script>
<template>
  <div class="panel flex flex-col items-center gap-1.5 px-6 py-10 text-center">
    <UIcon :name="icon" class="mb-1 size-7 text-dimmed" />
    <h2 class="font-semibold">{{ title }}</h2>
    <p v-if="description" class="text-sm text-muted">{{ description }}</p>
    <slot />
  </div>
</template>

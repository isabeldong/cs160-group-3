<script setup lang="ts">
import type { Component } from 'vue'
defineProps<{ icon: Component; title: string; description?: string }>()
</script>
<template>
  <div class="flex flex-col items-center gap-2 px-6 py-10 text-center">
    <component :is="icon" class="mb-1 size-12 text-muted" :stroke-width="1.75" />
    <h2 class="text-[22px] font-bold">{{ title }}</h2>
    <p v-if="description" class="text-[15px] text-muted">{{ description }}</p>
    <slot />
  </div>
</template>

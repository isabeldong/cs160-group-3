<script setup lang="ts">
import type { Tone } from '~/utils/labels'
defineProps<{ items: string[]; icon: string; tone: Tone }>()
</script>
<template>
  <div class="flex flex-wrap gap-1.5"><Pill v-for="item in items" :key="item" :text="item" :icon="icon" :tone="tone" /></div>
</template>

<script setup lang="ts">
import type { Component } from 'vue'
import type { Tone } from '~/utils/labels'
defineProps<{ items: string[]; icon: Component; tone: Tone }>()
</script>
<template>
  <div class="flex flex-wrap gap-2"><Pill v-for="item in items" :key="item" :text="item" :icon="icon" :tone="tone" /></div>
</template>

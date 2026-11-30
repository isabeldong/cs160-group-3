<script setup lang="ts">
import type { Component } from 'vue'
defineProps<{ icon: Component; label: string; href?: string | null }>()
</script>
<template>
  <a v-if="href" :href="href" :aria-label="label" :title="label" class="inline-flex size-11 items-center justify-center rounded-full bg-accent/15 text-accent">
    <component :is="icon" class="size-5" :stroke-width="2.25" />
  </a>
  <button v-else type="button" :aria-label="label" :title="label" class="inline-flex size-11 items-center justify-center rounded-full bg-accent/15 text-accent">
    <component :is="icon" class="size-5" :stroke-width="2.25" />
  </button>
</template>

<script setup lang="ts">
import type { Component } from 'vue'
// Large, full-width button — big enough for a thumb with full hands (BigButtonStyle in Swift).
const props = withDefaults(defineProps<{
  kind?: 'primary' | 'secondary' | 'danger'; icon?: Component | null; loading?: boolean; disabled?: boolean
  to?: string; type?: 'button' | 'submit'
}>(), { kind: 'primary', icon: null, type: 'button' })
const classes = computed(() => [
  'inline-flex min-h-14 w-full items-center justify-center gap-2 rounded-2xl px-3 text-[17px] font-semibold transition active:scale-[0.98] active:opacity-80 disabled:pointer-events-none disabled:opacity-40',
  { primary: 'bg-accent text-white', secondary: 'bg-accent/15 text-accent', danger: 'bg-danger/15 text-danger' }[props.kind],
])
</script>
<template>
  <NuxtLink v-if="to" :to="to" :class="classes"><component :is="icon" v-if="icon" class="size-5" :stroke-width="2.5" /><slot /></NuxtLink>
  <button v-else :type="type" :class="classes" :disabled="disabled || loading">
    <Spinner v-if="loading" />
    <template v-else><component :is="icon" v-if="icon" class="size-5" :stroke-width="2.5" /><slot /></template>
  </button>
</template>

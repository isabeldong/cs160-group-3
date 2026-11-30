<script setup lang="ts">
import type { Component } from 'vue'
import type { Tone } from '~/utils/labels'
defineProps<{ value: string; label: string; icon: Component; tone: Tone; to?: string }>()
const NuxtLink = resolveComponent('NuxtLink')
</script>
<template>
  <component :is="to ? NuxtLink : 'div'" :to="to" class="flex flex-col gap-2.5 rounded-card bg-card p-4 transition active:scale-[0.99]">
    <component :is="icon" :class="['size-6', toneText[tone]]" />
    <span class="font-rounded text-[34px] font-bold leading-none">{{ value }}</span>
    <span class="min-h-10 text-[15px] font-medium text-muted">{{ label }}</span>
  </component>
</template>

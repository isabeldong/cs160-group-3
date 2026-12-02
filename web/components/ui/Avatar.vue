<script setup lang="ts">
import type { Tone } from '~/utils/labels'
withDefaults(defineProps<{ initials: string; size?: number; tone?: Tone | 'gray' }>(), { size: 40, tone: 'gray' })
</script>
<template>
  <span class="inline-flex shrink-0 items-center justify-center rounded-full bg-brown-100 font-medium text-brown-800"
    :style="{ width: `${size}px`, height: `${size}px`, fontSize: `${Math.max(10, size * 0.38)}px` }" aria-hidden="true">{{ initials }}</span>
</template>

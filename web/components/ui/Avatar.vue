<script setup lang="ts">
import type { Tone } from '~/utils/labels'
const props = withDefaults(defineProps<{ initials: string; size?: number; tone?: Tone | 'gray' }>(), { size: 40, tone: 'accent' })
const bg = computed(() => (props.tone === 'gray' ? 'bg-gradient-to-b from-zinc-400 to-zinc-500' : toneSolid[props.tone]))
</script>
<template>
  <span :class="['inline-flex shrink-0 items-center justify-center rounded-full font-rounded font-semibold text-white', bg]"
    :style="{ width: `${size}px`, height: `${size}px`, fontSize: `${size * 0.38}px` }" aria-hidden="true">{{ initials }}</span>
</template>

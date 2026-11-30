<script setup lang="ts">
import type { Component } from 'vue'
import type { Tone } from '~/utils/labels'
const props = withDefaults(defineProps<{ icon: Component; tone?: Tone; size?: number; solid?: boolean }>(), { tone: 'accent', size: 36 })
</script>
<template>
  <span :class="['inline-flex shrink-0 items-center justify-center', solid ? `${toneSolid[props.tone]} text-white` : `${toneTint[props.tone]} ${toneText[props.tone]}`]"
    :style="{ width: `${size}px`, height: `${size}px`, borderRadius: `${size * 0.3}px` }" aria-hidden="true">
    <component :is="icon" :style="{ width: `${size * 0.48}px`, height: `${size * 0.48}px` }" :stroke-width="2.25" />
  </span>
</template>

<script setup lang="ts">
import type { Component } from 'vue'
import type { Tone } from '~/utils/labels'
const props = withDefaults(defineProps<{ text: string; icon?: Component | null; tone?: Tone }>(), { tone: 'muted', icon: null })
</script>
<template>
  <span :class="['inline-flex shrink-0 items-center gap-1 rounded-full px-2.5 py-1 text-xs font-semibold', toneText[props.tone], toneTint[props.tone]]">
    <component :is="icon" v-if="icon" class="size-3.5" :stroke-width="2.5" />
    {{ text }}
  </span>
</template>

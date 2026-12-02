<script setup lang="ts">
import type { Tone } from '~/utils/labels'
withDefaults(defineProps<{ text: string; icon?: string | null; tone?: Tone }>(), { tone: 'muted', icon: null })
</script>
<template>
  <UBadge :label="text" :icon="icon ?? undefined" :color="toneColor[tone]" variant="subtle" class="shrink-0 ring-0" />
</template>

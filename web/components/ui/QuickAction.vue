<script setup lang="ts">
import type { Tone } from '~/utils/labels'
// Call / directions shortcut. Pass `href` for a link (null = unavailable), or listen to click.
const props = withDefaults(defineProps<{ title: string; icon: string; tone?: Tone; href?: string | null }>(), { tone: 'accent', href: undefined })
const external = computed(() => !!props.href && !props.href.startsWith('tel:'))
</script>
<template>
  <UButton :to="href ?? undefined" :disabled="href === null" :target="external ? '_blank' : undefined" :icon="icon" :label="title"
    :color="tone === 'accent' ? 'neutral' : toneColor[tone]" variant="outline" size="lg" class="min-w-0 flex-1 justify-center" />
</template>

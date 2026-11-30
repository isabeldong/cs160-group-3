<script setup lang="ts">
import type { Tone } from '~/utils/labels'
// Call / directions shortcut. Pass `href` for a link (null = unavailable), or listen to click.
const props = withDefaults(defineProps<{ title: string; icon: string; tone?: Tone; href?: string | null }>(), { tone: 'accent', href: undefined })
const external = computed(() => !!props.href && !props.href.startsWith('tel:'))
</script>
<template>
  <UButton :to="href ?? undefined" :disabled="href === null" :target="external ? '_blank' : undefined"
    :color="tone === 'accent' ? 'neutral' : toneColor[tone]" variant="outline" size="lg"
    class="min-w-0 flex-1 flex-col justify-center gap-1 py-2.5">
    <UIcon :name="icon" class="size-5" />
    <span class="max-w-full truncate text-xs">{{ title }}</span>
  </UButton>
</template>

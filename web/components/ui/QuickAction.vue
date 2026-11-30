<script setup lang="ts">
import type { Component } from 'vue'
import type { Tone } from '~/utils/labels'
// Square quick-action tile (navigate, call, …). Pass `href` for a link (null = unavailable), or listen to click.
const props = withDefaults(defineProps<{ title: string; icon: Component; tone?: Tone; href?: string | null }>(), { tone: 'accent', href: undefined })
const classes = computed(() => ['flex min-h-[72px] min-w-0 flex-1 flex-col items-center justify-center gap-1.5 rounded-2xl px-1 transition active:scale-[0.98] aria-disabled:pointer-events-none aria-disabled:opacity-40', toneText[props.tone], toneTint[props.tone]])
const external = computed(() => !!props.href && !props.href.startsWith('tel:'))
</script>
<template>
  <a v-if="href !== undefined" :href="href ?? undefined" :class="classes" :aria-disabled="!href" :target="external ? '_blank' : undefined" :rel="external ? 'noopener' : undefined">
    <component :is="icon" class="size-6" :stroke-width="2.25" />
    <span class="max-w-full truncate text-xs font-semibold">{{ title }}</span>
  </a>
  <button v-else type="button" :class="classes">
    <component :is="icon" class="size-6" :stroke-width="2.25" />
    <span class="max-w-full truncate text-xs font-semibold">{{ title }}</span>
  </button>
</template>

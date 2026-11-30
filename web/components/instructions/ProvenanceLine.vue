<script setup lang="ts">
import { BadgeCheck, Hourglass, History } from 'lucide-vue-next'
import type { InstructionNote } from '~/utils/models'
// "Confirmed by Dana R. · Nov 20" provenance line.
const props = defineProps<{ note: InstructionNote }>()
const n = computed(() => props.note)
const icon = computed(() => {
  if (n.value.status === 'pending') return Hourglass
  if (n.value.status === 'superseded') return History
  return n.value.confirmedBy ? BadgeCheck : sourceInfo[n.value.source].icon
})
const color = computed(() =>
  n.value.status === 'pending' ? 'text-attention' : n.value.status === 'confirmed' && n.value.confirmedBy ? 'text-confirmed' : 'text-muted')
const text = computed(() => {
  if (n.value.status === 'confirmed' && n.value.confirmedBy && n.value.confirmedAt) {
    return `Confirmed by ${shortName(n.value.confirmedBy)} · ${stamp(n.value.confirmedAt)}`
  }
  const date = n.value.createdAt ? stamp(n.value.createdAt) : 'undated'
  const who = n.value.source === 'volunteer' ? shortName(n.value.author) : sourceInfo[n.value.source].label
  return n.value.status === 'pending' ? `Not confirmed · ${who} · ${date}` : `${who} · ${date}`
})
</script>
<template>
  <p :class="['flex items-center gap-1.5 text-xs', color]">
    <component :is="icon" class="size-3.5 shrink-0" :stroke-width="2.5" />
    <span>{{ text }}</span>
  </p>
</template>

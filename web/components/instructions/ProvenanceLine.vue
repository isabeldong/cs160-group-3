<script setup lang="ts">
import type { InstructionNote } from '~/utils/models'
// "Confirmed by Dana R. · Nov 20" provenance line.
const props = defineProps<{ note: InstructionNote }>()
const n = computed(() => props.note)
const icon = computed(() => {
  if (n.value.status === 'pending') return 'i-lucide-hourglass'
  if (n.value.status === 'superseded') return 'i-lucide-history'
  return n.value.confirmedBy ? 'i-lucide-badge-check' : sourceInfo[n.value.source].icon
})
const color = computed(() =>
  n.value.status === 'pending' ? 'text-warning' : n.value.status === 'confirmed' && n.value.confirmedBy ? 'text-success' : 'text-muted')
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
    <UIcon :name="icon" class="size-3.5 shrink-0" />
    <span>{{ text }}</span>
  </p>
</template>

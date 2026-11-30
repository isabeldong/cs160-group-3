<script setup lang="ts">
import { ChevronRight, History } from 'lucide-vue-next'
import type { Recipient } from '~/utils/models'
const props = defineProps<{ recipient: Recipient }>()
const past = computed(() => props.recipient.notes.filter((n) => n.status === 'superseded'))
</script>
<template>
  <details v-if="past.length" class="group rounded-card bg-card p-4">
    <summary class="flex cursor-pointer list-none items-center gap-2 text-[15px] font-semibold text-accent [&::-webkit-details-marker]:hidden">
      <History class="size-4" :stroke-width="2.5" />
      <span class="flex-1">Earlier instructions ({{ past.length }})</span>
      <ChevronRight class="size-4 transition-transform group-open:rotate-90" />
    </summary>
    <div class="mt-3 flex flex-col gap-3">
      <div v-for="note in past" :key="note.id" class="flex flex-col gap-0.5">
        <p class="text-[11px] font-bold uppercase text-muted">{{ kindInfo[note.kind].title }}</p>
        <p class="text-muted line-through">{{ note.text }}</p>
        <ProvenanceLine :note="note" />
      </div>
    </div>
  </details>
</template>

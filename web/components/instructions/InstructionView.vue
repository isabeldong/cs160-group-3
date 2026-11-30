<script setup lang="ts">
import type { InstructionKind, Recipient } from '~/utils/models'
// Shows one instruction kind for a recipient, including conflicts side by side.
const props = withDefaults(defineProps<{ recipient: Recipient; kind: InstructionKind; large?: boolean; showTitle?: boolean }>(), { showTitle: true })
const state = computed(() => instructionState(props.recipient, props.kind))
</script>
<template>
  <div class="flex w-full flex-col gap-2">
    <p v-if="showTitle" class="flex items-center gap-1.5 text-xs font-bold uppercase text-muted">
      <component :is="kindInfo[kind].icon" class="size-3.5" :stroke-width="2.5" />{{ kindInfo[kind].title }}
    </p>
    <template v-if="state.type === 'confirmed' || state.type === 'unconfirmed'">
      <p :class="large ? 'text-xl font-semibold leading-snug' : 'text-[17px]'">{{ state.note.text }}</p>
      <ProvenanceLine :note="state.note" />
    </template>
    <ConflictView v-else-if="state.type === 'conflict'" :notes="state.notes" :large="large" />
    <p v-else class="text-[15px] text-muted">No instruction on file. Ask the coordinator if you're unsure.</p>
  </div>
</template>

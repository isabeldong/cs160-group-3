<script setup lang="ts">
import { AlertTriangle } from 'lucide-vue-next'
import type { InstructionNote } from '~/utils/models'
defineProps<{ notes: InstructionNote[]; large?: boolean }>()
</script>
<template>
  <div class="flex flex-col gap-2.5">
    <p class="flex items-center gap-1.5 text-[15px] font-semibold text-attention">
      <AlertTriangle class="size-4 shrink-0" :stroke-width="2.5" />These notes disagree — check with the coordinator
    </p>
    <div v-for="note in notes" :key="note.id" class="flex flex-col gap-1 rounded-xl border border-attention/25 bg-attention/[0.08] p-3">
      <p :class="large ? 'text-[17px] font-semibold' : 'text-[17px]'">{{ note.text }}</p>
      <ProvenanceLine :note="note" />
    </div>
  </div>
</template>

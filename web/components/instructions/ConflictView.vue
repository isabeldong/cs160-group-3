<script setup lang="ts">
import type { InstructionNote } from '~/utils/models'
defineProps<{ notes: InstructionNote[]; large?: boolean }>()
</script>
<template>
  <div class="flex flex-col gap-2.5">
    <p class="flex items-center gap-1.5 text-sm font-semibold text-warning">
      <UIcon name="i-lucide-triangle-alert" class="size-4 shrink-0" />These notes disagree — check with the coordinator
    </p>
    <div v-for="note in notes" :key="note.id" class="flex flex-col gap-1 rounded-md border border-warning/30 bg-warning/5 p-3">
      <p :class="large ? 'text-base font-semibold' : 'text-base'">{{ note.text }}</p>
      <ProvenanceLine :note="note" />
    </div>
  </div>
</template>

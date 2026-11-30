<script setup lang="ts">
import type { InstructionKind, Recipient } from '~/utils/models'
import { stateNeedsReview } from '~/utils/models'
const props = defineProps<{ recipient: Recipient; kind: InstructionKind; coordinatorName: string }>()
const emit = defineEmits<{ edit: [] }>()
const store = useStore()
const state = computed(() => instructionState(props.recipient, props.kind))
const reviewNotes = computed(() => state.value.type === 'conflict' ? state.value.notes : state.value.type === 'unconfirmed' ? [state.value.note] : [])
</script>
<template>
  <AppCard>
    <div class="flex items-center gap-2">
      <p class="flex flex-1 items-center gap-2 font-semibold"><UIcon :name="kindInfo[kind].icon" class="size-5" />{{ kindInfo[kind].title }}</p>
      <Pill v-if="stateNeedsReview(state)" text="Needs review" icon="i-lucide-triangle-alert" tone="attention" />
      <UButton :label="state.type === 'missing' ? 'Add' : 'Edit'" color="neutral" variant="ghost" size="sm" @click="emit('edit')" />
    </div>

    <p v-if="state.type === 'missing'" class="text-sm text-muted">
      {{ kind === 'noAnswer' ? `Using program guidance: ${Program.noAnswerSteps.join(' ')}` : 'Nothing on file.' }}
    </p>
    <template v-else-if="state.type === 'confirmed'">
      <p>{{ state.note.text }}</p>
      <ProvenanceLine :note="state.note" />
      <UButton v-if="!state.note.confirmedBy" icon="i-lucide-badge-check" label="Confirm as current" variant="soft" size="sm" class="self-start" @click="store.confirm(state.note.id, recipient.id, coordinatorName)" />
    </template>
    <template v-else>
      <p v-if="state.type === 'conflict'" class="text-sm text-warning">Volunteers see both of these until you pick one.</p>
      <div v-for="note in reviewNotes" :key="note.id" class="flex flex-col gap-2 rounded-md border border-default p-3">
        <p>{{ note.text }}</p>
        <ProvenanceLine :note="note" />
        <div class="flex gap-2">
          <UButton icon="i-lucide-badge-check" label="Keep this one" color="success" size="sm" @click="store.confirm(note.id, recipient.id, coordinatorName)" />
          <UButton v-if="note.status === 'pending'" label="Dismiss" color="neutral" variant="ghost" size="sm" @click="store.dismiss(note.id, recipient.id)" />
        </div>
      </div>
    </template>
  </AppCard>
</template>

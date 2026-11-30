<script setup lang="ts">
import { AlertTriangle, BadgeCheck } from 'lucide-vue-next'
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
      <p class="flex flex-1 items-center gap-2 font-semibold"><component :is="kindInfo[kind].icon" class="size-5" />{{ kindInfo[kind].title }}</p>
      <Pill v-if="stateNeedsReview(state)" text="Needs review" :icon="AlertTriangle" tone="attention" />
      <button type="button" class="text-[17px] text-accent" @click="emit('edit')">{{ state.type === 'missing' ? 'Add' : 'Edit' }}</button>
    </div>

    <p v-if="state.type === 'missing'" class="text-[15px] text-muted">
      {{ kind === 'noAnswer' ? `Using program guidance: ${Program.noAnswerSteps.join(' ')}` : 'Nothing on file.' }}
    </p>
    <template v-else-if="state.type === 'confirmed'">
      <p>{{ state.note.text }}</p>
      <ProvenanceLine :note="state.note" />
      <button v-if="!state.note.confirmedBy" type="button" class="flex items-center gap-1.5 self-start text-[15px] font-semibold text-accent"
        @click="store.confirm(state.note.id, recipient.id, coordinatorName)"><BadgeCheck class="size-4" />Confirm as current</button>
    </template>
    <template v-else>
      <p v-if="state.type === 'conflict'" class="text-[15px] text-attention">Volunteers see both of these until you pick one.</p>
      <div v-for="note in reviewNotes" :key="note.id" class="flex flex-col gap-2 rounded-xl bg-surface p-3">
        <p>{{ note.text }}</p>
        <ProvenanceLine :note="note" />
        <div class="flex gap-2">
          <button type="button" class="flex items-center gap-1.5 rounded-full bg-confirmed px-3 py-1.5 text-[15px] font-semibold text-white"
            @click="store.confirm(note.id, recipient.id, coordinatorName)"><BadgeCheck class="size-4" />Keep this one</button>
          <button v-if="note.status === 'pending'" type="button" class="rounded-full bg-danger/15 px-3 py-1.5 text-[15px] text-danger"
            @click="store.dismiss(note.id, recipient.id)">Dismiss</button>
        </div>
      </div>
    </template>
  </AppCard>
</template>

<script setup lang="ts">
import { ArrowRightCircle, Clock, Mic, Phone } from 'lucide-vue-next'
import type { DeliveryOutcome, InstructionKind, Recipient } from '~/utils/models'
import { outcomeNeedsFollowUp, outcomeNextStep } from '~/utils/models'
const props = defineProps<{ shiftId: string; recipient: Recipient; mode: 'delivered' | 'problem' }>()
const emit = defineEmits<{ close: [] }>()
const store = useStore()

const options = computed<DeliveryOutcome[]>(() =>
  props.mode === 'delivered' ? ['handedToRecipient', 'leftAtDropOff', 'wellnessConcern'] : PROBLEM_OUTCOMES)
const outcome = ref<DeliveryOutcome | null>(props.mode === 'delivered' ? 'handedToRecipient' : null)
const note = ref('')
const suggestChange = ref(false)
const suggestKind = ref<InstructionKind>('entry')
const suggestText = ref('')
const now = new Date()

const notePrompt = computed(() => ({
  noAnswer: 'e.g. Knocked twice and called — no answer.',
  couldNotAccess: "e.g. Lobby door locked, buzzer didn't work.",
  wellnessConcern: 'What did you notice?',
} as Partial<Record<DeliveryOutcome, string>>)[outcome.value ?? 'other'] ?? 'Optional')

const tiles: Record<string, string> = {
  confirmed: 'border-confirmed/30 text-confirmed', attention: 'border-attention/30 text-attention',
  danger: 'border-danger/30 text-danger', muted: 'border-muted/30 text-muted',
}
const selectedTiles: Record<string, string> = { confirmed: 'bg-confirmed', attention: 'bg-attention', danger: 'bg-danger', muted: 'bg-muted' }

function save() {
  const user = store.currentUser
  if (!outcome.value || !user) return
  store.record({
    id: newID(), shiftID: props.shiftId, recipientID: props.recipient.id, volunteerID: user.id, outcome: outcome.value,
    note: note.value.trim(), timestamp: new Date(), needsFollowUp: outcomeNeedsFollowUp(outcome.value), resolvedAt: null, resolution: null,
  })
  const text = suggestText.value.trim()
  if (suggestChange.value && text) store.suggestInstruction(props.recipient.id, suggestKind.value, text, user.name)
  emit('close')
}
</script>

<template>
  <Sheet :title="mode === 'delivered' ? 'Mark delivered' : 'Report a problem'" @close="emit('close')">
    <div class="flex flex-col gap-5 pt-1">
      <div class="grid grid-cols-2 gap-2.5" role="radiogroup">
        <button v-for="o in options" :key="o" type="button" role="radio" :aria-checked="outcome === o"
          :class="['flex min-h-[92px] flex-col items-start gap-2.5 rounded-2xl border p-3.5 text-left transition',
            outcome === o ? `${selectedTiles[outcomeInfo[o].tone]} border-transparent text-white` : `bg-card ${tiles[outcomeInfo[o].tone]}`]"
          @click="outcome = o">
          <component :is="outcomeInfo[o].icon" class="size-6" />
          <span class="text-[15px] font-semibold">{{ outcomeInfo[o].title }}</span>
        </button>
      </div>

      <AppCard v-if="outcome && outcomeNextStep(outcome)">
        <p class="flex items-center gap-2 font-semibold text-attention"><ArrowRightCircle class="size-5" />What to do next</p>
        <p>{{ outcomeNextStep(outcome) }}</p>
        <BigButton v-if="phoneLink(store.coordinator?.phone)" kind="secondary" :icon="Phone" @click="openLink(phoneLink(store.coordinator?.phone))">
          Call {{ store.coordinator ? firstName(store.coordinator.name) : 'coordinator' }}
        </BigButton>
      </AppCard>

      <label class="flex flex-col gap-2">
        <span class="font-semibold">Add a note</span>
        <textarea v-model="note" rows="3" class="field resize-none" :placeholder="notePrompt" />
        <span class="flex items-center gap-1.5 text-xs text-muted"><Mic class="size-3.5" />Tip: use your keyboard's dictation to speak the note.</span>
      </label>

      <AppCard>
        <Toggle v-model="suggestChange">
          <span class="block font-semibold">An instruction needs updating</span>
          <span class="block text-[15px] text-muted">Your note goes to the coordinator to confirm.</span>
        </Toggle>
        <template v-if="suggestChange">
          <select v-model="suggestKind" class="field-inset" aria-label="Which instruction">
            <option v-for="k in INSTRUCTION_KINDS" :key="k" :value="k">{{ kindInfo[k].title }}</option>
          </select>
          <textarea v-model="suggestText" rows="2" class="field-inset resize-none" placeholder="What should it say?" />
        </template>
      </AppCard>

      <p class="flex items-center gap-1.5 text-[13px] text-muted"><Clock class="size-4" />Time recorded automatically: {{ timeOf(now) }}</p>
    </div>
    <template #footer><BigButton :disabled="!outcome" @click="save">Save</BigButton></template>
  </Sheet>
</template>

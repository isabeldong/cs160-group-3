<script setup lang="ts">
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
      <div class="grid gap-2 sm:grid-cols-2" role="radiogroup" aria-label="Outcome">
        <UButton v-for="o in options" :key="o" role="radio" :aria-checked="outcome === o" :icon="outcomeInfo[o].icon" :label="outcomeInfo[o].title"
          :color="outcome === o ? toneColor[outcomeInfo[o].tone] : 'neutral'" :variant="outcome === o ? 'solid' : 'outline'" size="lg" class="min-h-12"
          @click="outcome = o" />
      </div>

      <AppCard v-if="outcome && outcomeNextStep(outcome)">
        <p class="flex items-center gap-2 font-semibold text-warning"><UIcon name="i-lucide-circle-arrow-right" class="size-5" />What to do next</p>
        <p>{{ outcomeNextStep(outcome) }}</p>
        <BigButton v-if="phoneLink(store.coordinator?.phone)" kind="secondary" icon="i-lucide-phone" @click="openLink(phoneLink(store.coordinator?.phone))">
          Call {{ store.coordinator ? firstName(store.coordinator.name) : 'coordinator' }}
        </BigButton>
      </AppCard>

      <label class="flex flex-col gap-2">
        <span class="font-semibold">Add a note</span>
        <UTextarea v-model="note" :rows="3" :placeholder="notePrompt" autoresize class="w-full" />
        <span class="flex items-center gap-1.5 text-xs text-muted"><UIcon name="i-lucide-mic" class="size-3.5" />Tip: use your keyboard's dictation to speak the note.</span>
      </label>

      <AppCard>
        <Toggle v-model="suggestChange">
          <span class="block font-semibold">An instruction needs updating</span>
          <span class="block text-sm text-muted">Your note goes to the coordinator to confirm.</span>
        </Toggle>
        <template v-if="suggestChange">
          <USelect v-model="suggestKind" :items="INSTRUCTION_KINDS.map((k) => ({ label: kindInfo[k].title, value: k }))" aria-label="Which instruction" class="w-full" />
          <UTextarea v-model="suggestText" :rows="2" placeholder="What should it say?" autoresize class="w-full" />
        </template>
      </AppCard>

      <p class="flex items-center gap-1.5 text-xs text-muted"><UIcon name="i-lucide-clock" class="size-4" />Time recorded automatically: {{ timeOf(now) }}</p>
    </div>
    <template #footer><BigButton :disabled="!outcome" @click="save">Save</BigButton></template>
  </Sheet>
</template>

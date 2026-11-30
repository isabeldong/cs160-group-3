<script setup lang="ts">
import type { InstructionKind, Recipient } from '~/utils/models'
const props = defineProps<{ recipient: Recipient }>()
const emit = defineEmits<{ close: [] }>()
const store = useStore()
const kind = ref<InstructionKind>('entry')
const text = ref('')
function send() {
  const user = store.currentUser
  if (user && text.value.trim()) store.suggestInstruction(props.recipient.id, kind.value, text.value.trim(), user.name)
  emit('close')
}
</script>
<template>
  <Sheet title="Suggest an update" action-label="Send" :action-disabled="!text.trim()" @close="emit('close')" @action="send">
    <div class="flex flex-col gap-5 pt-1">
      <div class="flex flex-col gap-1.5">
        <div class="flex flex-wrap gap-2" role="radiogroup" aria-label="Instruction">
          <UButton v-for="k in INSTRUCTION_KINDS" :key="k" role="radio" :aria-checked="kind === k" :icon="kindInfo[k].icon" :label="kindInfo[k].title"
            :variant="kind === k ? 'solid' : 'outline'" :color="kind === k ? 'primary' : 'neutral'" @click="kind = k" />
        </div>
        <p class="px-1 text-xs text-muted">Your note shows up next to the current instruction, marked as not confirmed, until {{ store.coordinator ? firstName(store.coordinator.name) : 'the coordinator' }} confirms it.</p>
      </div>
      <div class="flex flex-col gap-1.5">
        <p class="eyebrow px-1">Current</p>
        <AppCard><InstructionView :recipient="recipient" :kind="kind" :show-title="false" /></AppCard>
      </div>
      <label class="flex flex-col gap-1.5">
        <span class="eyebrow px-1">What should it say?</span>
        <UTextarea v-model="text" :rows="4" placeholder="e.g. Use the side door — front is locked now" autoresize class="w-full" />
      </label>
    </div>
  </Sheet>
</template>

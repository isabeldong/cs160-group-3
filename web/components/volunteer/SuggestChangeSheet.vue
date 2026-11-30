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
          <button v-for="k in INSTRUCTION_KINDS" :key="k" type="button" role="radio" :aria-checked="kind === k"
            :class="['flex items-center gap-1.5 rounded-full px-3 py-2 text-[15px] font-medium', kind === k ? 'bg-accent text-white' : 'bg-card']"
            @click="kind = k"><component :is="kindInfo[k].icon" class="size-4" />{{ kindInfo[k].title }}</button>
        </div>
        <p class="px-1 text-[13px] text-muted">Your note shows up next to the current instruction, marked as not confirmed, until {{ store.coordinator ? firstName(store.coordinator.name) : 'the coordinator' }} confirms it.</p>
      </div>
      <div class="flex flex-col gap-1.5">
        <p class="caption-title px-1">Current</p>
        <AppCard><InstructionView :recipient="recipient" :kind="kind" :show-title="false" /></AppCard>
      </div>
      <label class="flex flex-col gap-1.5">
        <span class="caption-title px-1">What should it say?</span>
        <textarea v-model="text" rows="4" class="field resize-none" placeholder="e.g. Use the side door — front is locked now" />
      </label>
    </div>
  </Sheet>
</template>

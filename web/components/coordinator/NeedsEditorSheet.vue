<script setup lang="ts">
import type { Recipient } from '~/utils/models'
const props = defineProps<{ recipient: Recipient }>()
const emit = defineEmits<{ close: [] }>()
const store = useStore()
const dietary = ref(props.recipient.dietaryNotes.join('\n'))
const accessibility = ref(props.recipient.accessibilityNotes.join('\n'))
const lines = (t: string) => t.split(/\r?\n/).map((s) => s.trim()).filter(Boolean)
function save() {
  store.updateDetails(props.recipient.id, lines(dietary.value), lines(accessibility.value))
  emit('close')
}
</script>
<template>
  <Sheet title="Needs & preferences" action-label="Save" @close="emit('close')" @action="save">
    <div class="flex flex-col gap-5 pt-1">
      <label class="flex flex-col gap-1.5">
        <span class="caption-title px-1">Dietary</span>
        <textarea v-model="dietary" rows="3" class="field resize-none" placeholder="One per line" />
        <span class="px-1 text-[13px] text-muted">e.g. Low sodium, No shellfish</span>
      </label>
      <label class="flex flex-col gap-1.5">
        <span class="caption-title px-1">Accessibility</span>
        <textarea v-model="accessibility" rows="3" class="field resize-none" placeholder="One per line" />
        <span class="px-1 text-[13px] text-muted">Only what a volunteer needs to complete the delivery — not medical history.</span>
      </label>
    </div>
  </Sheet>
</template>

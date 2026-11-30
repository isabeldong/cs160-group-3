<script setup lang="ts">
import type { FeedbackRating } from '~/utils/models'
const props = defineProps<{ shiftId: string }>()
const emit = defineEmits<{ close: [] }>()
const store = useStore()
const rating = ref<FeedbackRating | null>(null)
const comment = ref('')
function finish() {
  store.completeShift(props.shiftId, rating.value ? { rating: rating.value, comment: comment.value, submittedAt: new Date() } : null)
  emit('close')
}
</script>
<template>
  <Sheet cancel-label="Not yet" @close="emit('close')">
    <div class="flex flex-col gap-5 pt-2">
      <h2 class="text-[22px] font-bold">How did today's route go?</h2>
      <div class="flex gap-2.5">
        <button v-for="r in FEEDBACK_RATINGS" :key="r" type="button" :aria-pressed="rating === r"
          :class="['flex min-h-24 flex-1 flex-col items-center justify-center gap-2 rounded-2xl', rating === r ? 'bg-accent text-white' : 'bg-card text-accent']"
          @click="rating = r">
          <component :is="ratingInfo[r].icon" class="size-7" /><span class="text-[15px] font-semibold">{{ ratingInfo[r].title }}</span>
        </button>
      </div>
      <label class="flex flex-col gap-2">
        <span class="font-semibold">Anything the coordinator should know?</span>
        <textarea v-model="comment" rows="3" class="field resize-none" placeholder="Optional" />
      </label>
    </div>
    <template #footer><BigButton @click="finish">Finish route</BigButton></template>
  </Sheet>
</template>

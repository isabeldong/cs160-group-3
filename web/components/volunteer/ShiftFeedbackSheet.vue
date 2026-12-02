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
      <h2 class="text-lg font-semibold">How did today's route go?</h2>
      <div class="flex flex-col gap-2 sm:flex-row">
        <UButton v-for="r in FEEDBACK_RATINGS" :key="r" :aria-pressed="rating === r" :icon="ratingInfo[r].icon" :label="ratingInfo[r].title"
          :variant="rating === r ? 'solid' : 'outline'" :color="rating === r ? 'primary' : 'neutral'" size="lg" class="min-h-14 flex-1 justify-center"
          @click="rating = r" />
      </div>
      <label class="flex flex-col gap-2">
        <span class="font-semibold">Anything the coordinator should know?</span>
        <UTextarea v-model="comment" :rows="3" placeholder="Optional" autoresize class="w-full" />
      </label>
    </div>
    <template #footer><BigButton icon="i-lucide-flag" @click="finish">Finish route</BigButton></template>
  </Sheet>
</template>

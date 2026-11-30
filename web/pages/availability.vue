<script setup lang="ts">
import type { DayAvailability } from '~/utils/models'
definePageMeta({ role: 'volunteer' })
const store = useStore()
const me = store.currentUser!
const days = ref<DayAvailability[]>(me.availability.map((d) => ({ ...d })).sort((a, b) => displayOrder(a.weekday) - displayOrder(b.weekday)))
const note = ref(me.availabilityNote)
const router = useRouter()
function save() {
  store.updateAvailability(me.id, days.value, note.value)
  if (window.history.state?.back) router.back()
  else void navigateTo('/shifts')
}
</script>
<template>
  <div class="flex flex-col gap-4">
    <PageHeader title="Availability" back="/shifts" back-label="Shifts">
      <template #trailing><button type="button" class="text-[17px] font-semibold text-accent" @click="save">Save</button></template>
    </PageHeader>
    <p class="text-muted">Your coordinator uses this to assign routes. Deliveries run {{ Program.deliveryWindow }}.</p>
    <AvailabilityEditor v-model:days="days" v-model:note="note" />
    <BigButton @click="save">Save</BigButton>
  </div>
</template>

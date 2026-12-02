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
useHead({ title: 'Availability' })
</script>
<template>
  <div class="flex flex-col gap-4">
    <PageHeader title="Availability" back="/shifts" back-label="Shifts">
      <template #trailing><UButton label="Save" icon="i-lucide-check" @click="save" /></template>
    </PageHeader>
    <AvailabilityEditor v-model:days="days" v-model:note="note" />
    <BigButton icon="i-lucide-check" @click="save">Save</BigButton>
  </div>
</template>

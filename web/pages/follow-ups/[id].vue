<script setup lang="ts">
import { Check, CheckCircle2, ChevronRight, Phone, SquarePen, UserRoundX, Siren } from 'lucide-vue-next'
definePageMeta({ role: 'coordinator' })
const store = useStore()
const id = useRoute().params.id as string
const report = computed(() => store.reports.find((r) => r.id === id) ?? null)
const recipient = computed(() => store.recipient(report.value?.recipientID))
const volunteer = computed(() => store.person(report.value?.volunteerID))
const resolution = ref('')
const editing = ref(false)
</script>
<template>
  <div v-if="report && recipient" class="flex flex-col gap-4">
    <PageHeader title="Delivery problem" back="/follow-ups" back-label="Follow-ups" />

    <AppCard roomy>
      <div class="flex items-center gap-3">
        <IconBadge :icon="outcomeInfo[report.outcome].icon" :tone="outcomeInfo[report.outcome].tone" :size="48" />
        <div><p class="text-xl font-bold">{{ outcomeInfo[report.outcome].title }}</p><p class="text-[15px] text-muted">{{ longDay(report.timestamp) }} at {{ timeOf(report.timestamp) }}</p></div>
      </div>
      <p v-if="report.note" class="italic">“{{ report.note }}”</p>
      <div v-if="volunteer" class="flex items-center">
        <p class="flex-1 text-[15px]">Reported by {{ volunteer.name }}</p>
        <a v-if="phoneLink(volunteer.phone)" :href="phoneLink(volunteer.phone)!" class="flex items-center gap-1.5 rounded-full bg-accent/15 px-3 py-1.5 text-[15px] font-medium text-accent"><Phone class="size-4" />Call</a>
      </div>
    </AppCard>

    <NuxtLink :to="`/recipients/${recipient.id}`" class="flex items-center gap-2 rounded-card bg-card p-3.5">
      <RecipientRow :recipient="recipient" /><ChevronRight class="size-5 text-faint" />
    </NuxtLink>

    <div class="flex gap-2.5">
      <QuickAction :title="`Call ${recipient.firstName}`" :icon="Phone" :href="phoneLink(recipient.phone)" />
      <QuickAction title="Emergency contact" :icon="Siren" tone="attention" :href="phoneLink(recipient.emergencyContact)" />
    </div>

    <AppCard v-if="report.resolvedAt">
      <p class="flex items-center gap-2 font-semibold text-confirmed"><CheckCircle2 class="size-5" />Resolved {{ stamp(report.resolvedAt) }}</p>
      <p v-if="report.resolution">{{ report.resolution }}</p>
    </AppCard>
    <AppCard v-else>
      <p class="font-semibold">How was it resolved?</p>
      <textarea v-model="resolution" rows="3" class="field-inset resize-none" placeholder="e.g. Reached her daughter — Bernice was at a doctor's appointment." />
      <BigButton :icon="Check" :disabled="!resolution.trim()" @click="store.resolve(report.id, resolution.trim())">Mark resolved</BigButton>
    </AppCard>

    <BigButton kind="secondary" :icon="SquarePen" @click="editing = true">Update {{ recipient.firstName }}'s instructions</BigButton>
    <InstructionEditorSheet v-if="editing" :recipient-id="recipient.id" :initial-kind="null" @close="editing = false" />
  </div>
  <div v-else>
    <PageHeader title="Delivery problem" back="/follow-ups" back-label="Follow-ups" />
    <EmptyState :icon="UserRoundX" title="Report not found" />
  </div>
</template>

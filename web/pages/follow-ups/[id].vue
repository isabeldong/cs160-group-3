<script setup lang="ts">
definePageMeta({ role: 'coordinator' })
const store = useStore()
const id = useRoute().params.id as string
const report = computed(() => store.reports.find((r) => r.id === id) ?? null)
const recipient = computed(() => store.recipient(report.value?.recipientID))
const volunteer = computed(() => store.person(report.value?.volunteerID))
const resolution = ref('')
const editing = ref(false)
useHead(() => ({ title: report.value ? `${recipient.value ? displayName(recipient.value) : 'Recipient'} · ${outcomeInfo[report.value.outcome].title}` : 'Follow-up' }))
</script>
<template>
  <div v-if="report && recipient" class="flex flex-col gap-4">
    <PageHeader title="Delivery problem" back="/follow-ups" back-label="Follow-ups" />

    <AppCard roomy>
      <div class="flex items-center gap-3">
        <UIcon :name="outcomeInfo[report.outcome].icon" :class="['size-6 shrink-0', toneText[outcomeInfo[report.outcome].tone]]" />
        <div><p class="font-serif text-xl font-bold">{{ outcomeInfo[report.outcome].title }}</p><p class="text-sm text-muted">{{ longDay(report.timestamp) }} at {{ timeOf(report.timestamp) }}</p></div>
      </div>
      <p v-if="report.note" class="italic">“{{ report.note }}”</p>
      <div v-if="volunteer" class="flex items-center">
        <p class="flex-1 text-sm">Reported by {{ volunteer.name }}</p>
        <UButton v-if="phoneLink(volunteer.phone)" :to="phoneLink(volunteer.phone)!" icon="i-lucide-phone" label="Call" color="neutral" variant="outline" size="sm" />
      </div>
    </AppCard>

    <NuxtLink :to="`/recipients/${recipient.id}`" class="panel tappable flex items-center gap-2 p-3.5">
      <RecipientRow :recipient="recipient" /><UIcon name="i-lucide-chevron-right" class="size-5 text-dimmed" />
    </NuxtLink>

    <div class="flex gap-2.5">
      <QuickAction :title="`Call ${recipient.firstName}`" icon="i-lucide-phone" :href="phoneLink(recipient.phone)" />
      <QuickAction title="Emergency contact" icon="i-lucide-siren" tone="attention" :href="phoneLink(recipient.emergencyContact)" />
    </div>

    <AppCard v-if="report.resolvedAt">
      <p class="flex items-center gap-2 font-semibold text-success"><UIcon name="i-lucide-circle-check" class="size-5" />Resolved {{ stamp(report.resolvedAt) }}</p>
      <p v-if="report.resolution">{{ report.resolution }}</p>
    </AppCard>
    <AppCard v-else>
      <p class="font-semibold">Resolution</p>
      <UTextarea v-model="resolution" :rows="3" placeholder="What happened?" autoresize class="w-full" />
      <BigButton icon="i-lucide-check" :disabled="!resolution.trim()" @click="store.resolve(report.id, resolution.trim())">Mark resolved</BigButton>
    </AppCard>

    <BigButton kind="secondary" icon="i-lucide-square-pen" @click="editing = true">Update {{ recipient.firstName }}'s instructions</BigButton>
    <InstructionEditorSheet v-if="editing" :recipient-id="recipient.id" :initial-kind="null" @close="editing = false" />
  </div>
  <div v-else>
    <PageHeader title="Delivery problem" back="/follow-ups" back-label="Follow-ups" />
    <EmptyState icon="i-lucide-user-round-x" title="Report not found" />
  </div>
</template>

<script setup lang="ts">
import type { InstructionKind } from '~/utils/models'
// The shared recipient record. What the coordinator confirms here is exactly what every
// volunteer on the route sees at the stop.
definePageMeta({ role: 'coordinator' })
const store = useStore()
const id = useRoute().params.id as string
const r = computed(() => store.recipient(id))
const editor = ref<{ kind: InstructionKind | null } | null>(null)
const editingDetails = ref(false)
const editingInfo = ref(false)
const reports = computed(() => store.reportsForRecipient(id).slice(0, 5))
const coordinatorName = computed(() => store.currentUser?.name ?? 'Coordinator')
useHead(() => ({ title: r.value ? displayName(r.value) : 'Recipient' }))
</script>

<template>
  <div v-if="r" class="flex flex-col gap-4">
    <PageHeader :title="displayName(r)" back="/recipients" back-label="Recipients" />

    <AppCard>
      <div class="flex items-start gap-3">
        <div class="min-w-0 flex-1">
          <h1 class="text-xl font-semibold text-highlighted">{{ displayName(r) }}</h1>
          <p class="text-muted">{{ fullAddress(r) }}</p>
        </div>
        <UButton label="Edit details" icon="i-lucide-pencil" color="neutral" variant="outline" size="sm" @click="editingInfo = true" />
      </div>
      <div class="flex flex-wrap gap-1.5">
        <Pill :text="`${r.mealType} × ${r.mealCount}`" icon="i-lucide-shopping-bag" tone="accent" />
        <Pill v-for="route in store.routesContaining(r.id)" :key="route.id" :text="routeTitle(route)" />
      </div>
      <dl class="grid grid-cols-[auto_1fr_auto] items-center gap-x-4 gap-y-2 border-t border-default pt-3 text-sm">
        <dt class="text-muted">Phone</dt><dd>{{ r.phone || 'None on file' }}</dd>
        <UButton v-if="phoneLink(r.phone)" :to="phoneLink(r.phone)!" icon="i-lucide-phone" :aria-label="`Call ${r.firstName}`" color="neutral" variant="ghost" size="sm" />
        <span v-else />
        <dt class="text-muted">Emergency contact</dt><dd>{{ r.emergencyContact || 'None on file' }}</dd>
        <UButton v-if="phoneLink(r.emergencyContact)" :to="phoneLink(r.emergencyContact)!" icon="i-lucide-phone" aria-label="Call emergency contact" color="neutral" variant="ghost" size="sm" />
        <span v-else />
      </dl>
      <UButton :to="directionsLink(r)" target="_blank" icon="i-lucide-navigation" label="Directions" color="neutral" variant="outline" size="sm" class="self-start" />
    </AppCard>

    <BigButton icon="i-lucide-audio-lines" @click="editor = { kind: null }">Record an update</BigButton>

    <InstructionAdminCard v-for="kind in INSTRUCTION_KINDS" :key="kind" :recipient="r" :kind="kind" :coordinator-name="coordinatorName" @edit="editor = { kind }" />

    <AppCard>
      <div class="flex items-center"><p class="flex-1 font-semibold">Needs &amp; preferences</p><UButton label="Edit" icon="i-lucide-pencil" color="neutral" variant="outline" size="sm" @click="editingDetails = true" /></div>
      <p v-if="!r.dietaryNotes.length && !r.accessibilityNotes.length" class="text-muted">None recorded</p>
      <TagList v-if="r.dietaryNotes.length" :items="r.dietaryNotes" icon="i-lucide-utensils" tone="pending" />
      <TagList v-if="r.accessibilityNotes.length" :items="r.accessibilityNotes" icon="i-lucide-accessibility" tone="pending" />
    </AppCard>

    <AppCard v-if="reports.length">
      <p class="font-semibold">Recent deliveries</p>
      <div v-for="rep in reports" :key="rep.id" class="flex items-center gap-2.5">
        <UIcon :name="outcomeInfo[rep.outcome].icon" :class="['size-5 shrink-0', toneText[outcomeInfo[rep.outcome].tone]]" />
        <div>
          <p class="text-sm font-medium">{{ outcomeInfo[rep.outcome].title }}</p>
          <p class="text-xs text-muted">{{ dayTitle(rep.timestamp) }} at {{ timeOf(rep.timestamp) }} · {{ store.person(rep.volunteerID) ? shortName(store.person(rep.volunteerID)!.name) : '' }}</p>
        </div>
      </div>
    </AppCard>

    <NoteHistory :recipient="r" />

    <InstructionEditorSheet v-if="editor" :recipient-id="r.id" :initial-kind="editor.kind" @close="editor = null" />
    <RecipientDetailsSheet v-if="editingInfo" :recipient="r" @close="editingInfo = false" />
    <NeedsEditorSheet v-if="editingDetails" :recipient="r" @close="editingDetails = false" />
  </div>
  <div v-else>
    <PageHeader title="Recipient" back="/recipients" back-label="Recipients" />
    <EmptyState icon="i-lucide-user-x" title="Recipient not found" />
  </div>
</template>

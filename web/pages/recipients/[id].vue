<script setup lang="ts">
import { Accessibility, AudioLines, Navigation, Phone, ShoppingBag, UserX, Utensils } from 'lucide-vue-next'
import type { InstructionKind } from '~/utils/models'
// The shared recipient record. What the coordinator confirms here is exactly what every
// volunteer on the route sees at the stop.
definePageMeta({ role: 'coordinator' })
const store = useStore()
const id = useRoute().params.id as string
const r = computed(() => store.recipient(id))
const editor = ref<{ kind: InstructionKind | null } | null>(null)
const editingDetails = ref(false)
const reports = computed(() => store.reportsForRecipient(id).slice(0, 5))
const coordinatorName = computed(() => store.currentUser?.name ?? 'Coordinator')
</script>

<template>
  <div v-if="r" class="flex flex-col gap-4">
    <PageHeader :title="displayName(r)" back="/recipients" back-label="Recipients" />

    <AppCard roomy>
      <h1 class="text-[28px] font-bold">{{ displayName(r) }}</h1>
      <p class="-mt-2 text-muted">{{ fullAddress(r) }}</p>
      <div class="flex flex-wrap gap-2">
        <Pill :text="`${r.mealType} × ${r.mealCount}`" :icon="ShoppingBag" tone="accent" />
        <Pill v-for="route in store.routesContaining(r.id)" :key="route.id" :text="routeTitle(route)" />
      </div>
      <hr class="border-line">
      <dl class="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2">
        <dt>Phone</dt><dd class="text-right text-muted">{{ r.phone }}</dd>
        <dt>Emergency contact</dt><dd class="text-right text-muted">{{ r.emergencyContact }}</dd>
      </dl>
      <div class="flex gap-2.5">
        <QuickAction title="Call" :icon="Phone" :href="phoneLink(r.phone)" />
        <QuickAction title="Directions" :icon="Navigation" :href="directionsLink(r)" />
      </div>
    </AppCard>

    <BigButton :icon="AudioLines" @click="editor = { kind: null }">Record an update</BigButton>

    <InstructionAdminCard v-for="kind in INSTRUCTION_KINDS" :key="kind" :recipient="r" :kind="kind" :coordinator-name="coordinatorName" @edit="editor = { kind }" />

    <AppCard>
      <div class="flex items-center"><p class="flex-1 font-semibold">Needs &amp; preferences</p><button type="button" class="text-accent" @click="editingDetails = true">Edit</button></div>
      <p v-if="!r.dietaryNotes.length && !r.accessibilityNotes.length" class="text-muted">None recorded</p>
      <TagList v-if="r.dietaryNotes.length" :items="r.dietaryNotes" :icon="Utensils" tone="pending" />
      <TagList v-if="r.accessibilityNotes.length" :items="r.accessibilityNotes" :icon="Accessibility" tone="pending" />
    </AppCard>

    <AppCard v-if="reports.length">
      <p class="font-semibold">Recent deliveries</p>
      <div v-for="rep in reports" :key="rep.id" class="flex items-center gap-2.5">
        <component :is="outcomeInfo[rep.outcome].icon" :class="['size-5 shrink-0', toneText[outcomeInfo[rep.outcome].tone]]" />
        <div>
          <p class="text-[15px] font-medium">{{ outcomeInfo[rep.outcome].title }}</p>
          <p class="text-xs text-muted">{{ dayTitle(rep.timestamp) }} at {{ timeOf(rep.timestamp) }} · {{ store.person(rep.volunteerID) ? shortName(store.person(rep.volunteerID)!.name) : '' }}</p>
        </div>
      </div>
    </AppCard>

    <NoteHistory :recipient="r" />

    <InstructionEditorSheet v-if="editor" :recipient-id="r.id" :initial-kind="editor.kind" @close="editor = null" />
    <NeedsEditorSheet v-if="editingDetails" :recipient="r" @close="editingDetails = false" />
  </div>
  <div v-else>
    <PageHeader title="Recipient" back="/recipients" back-label="Recipients" />
    <EmptyState :icon="UserX" title="Recipient not found" />
  </div>
</template>

<script setup lang="ts">
import type { InstructionKind, Recipient } from '~/utils/models'
// Printable route sheet for the 9:30 pickup walkthrough and for volunteers who prefer
// paper (P2). It prints the same confirmed record the app shows, flags anything that
// isn't confirmed, and leaves a space to write each delivery time.
definePageMeta({ role: 'coordinator', layout: 'bare' })
const store = useStore()
const shiftId = useRoute().params.shiftId as string
const shift = computed(() => store.shift(shiftId))
const route = computed(() => store.route(shift.value?.routeID))
const stops = computed(() => (route.value ? store.stops(route.value) : []))
const volunteer = computed(() => store.person(shift.value?.volunteerID))
const coordinator = computed(() => store.currentUser ?? store.coordinator)
const printedAt = new Date()
const print = () => window.print()
const bags = computed(() => {
  const totals = new Map<string, number>()
  for (const r of stops.value) totals.set(r.mealType, (totals.get(r.mealType) ?? 0) + r.mealCount)
  return [...totals.entries()].map(([type, n]) => `${n} ${type.toLowerCase()}`).join(', ')
})
const kinds: InstructionKind[] = ['entry', 'dropOff', 'communication', 'noAnswer']
function lines(r: Recipient, kind: InstructionKind) {
  const s = instructionState(r, kind)
  if (s.type === 'missing') return kind === 'noAnswer' ? [{ text: Program.noAnswerSteps.join(' '), flag: null }] : []
  if (s.type === 'conflict') return s.notes.map((n) => ({ text: n.text, flag: 'NOT CONFIRMED: notes disagree, ask the coordinator' }))
  return [{ text: s.note.text, flag: s.type === 'unconfirmed' ? 'NOT CONFIRMED' : null }]
}
useHead(() => ({ title: route.value && shift.value ? `${routeName(route.value)} · ${monthDay(shift.value.date)} · Route sheet` : 'Route sheet' }))
</script>

<template>
  <div v-if="shift && route" class="mx-auto max-w-3xl bg-white px-6 py-6 text-[13px] leading-snug text-black print:max-w-none print:p-0">
    <div class="mb-5 flex items-center gap-2 print:hidden">
      <UButton :to="`/routes/${shift.id}`" icon="i-lucide-chevron-left" label="Back" color="neutral" variant="ghost" class="-ml-2.5" />
      <UButton icon="i-lucide-printer" label="Print" class="ml-auto" @click="print" />
    </div>

    <header class="border-b-2 border-black pb-2">
      <h1 class="text-lg font-bold">{{ routeTitle(route) }} · {{ longDay(shift.date) }}</h1>
      <p>Volunteer: <b>{{ volunteer?.name ?? '________________' }}</b> · Pickup {{ Program.pickupTime }}, {{ Program.pickupSite }} · Deliver {{ Program.deliveryWindow }}</p>
      <p>Coordinator: <b>{{ coordinator?.name }}</b> {{ coordinator?.phone }} · Bags: <b>{{ bags }}</b></p>
      <p class="mt-1">If someone needs urgent help, call 911 first, then the coordinator. Write down the time of each delivery. Keep this sheet out of view and hand it back after your route.</p>
    </header>

    <ol>
      <li v-for="(r, i) in stops" :key="r.id" class="break-inside-avoid border-b border-neutral-400 py-2.5">
        <div class="flex items-baseline gap-2">
          <span class="w-5 shrink-0 font-bold">{{ i + 1 }}.</span>
          <div class="min-w-0 flex-1">
            <p><b>{{ displayName(r) }}</b> · {{ fullAddress(r) }} · {{ r.phone }}</p>
            <p>{{ r.mealType }} × {{ r.mealCount }}<template v-if="r.dietaryNotes.length"> · {{ r.dietaryNotes.join(', ') }}</template><template v-if="r.accessibilityNotes.length"> · {{ r.accessibilityNotes.join(', ') }}</template></p>
            <template v-for="kind in kinds" :key="kind">
              <p v-for="(l, j) in lines(r, kind)" :key="j">
                <span class="font-semibold">{{ kindInfo[kind].title }}:</span> {{ l.text }}
                <b v-if="l.flag" class="whitespace-nowrap">[{{ l.flag }}]</b>
              </p>
            </template>
          </div>
          <span class="shrink-0 whitespace-nowrap">Time: ________</span>
        </div>
      </li>
    </ol>
    <p class="mt-3 text-[11px]">Printed {{ stamp(printedAt) }}. Instructions can change after printing; the app always has the current version.</p>
  </div>
</template>

<style>
@media print {
  @page { margin: 12mm; }
  html, body { background: #fff !important; }
}
</style>

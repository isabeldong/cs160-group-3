<script setup lang="ts">
import { AlertTriangle, CheckCircle2, ChevronRight, Info, MapPinOff, Navigation, Phone, ShieldCheck, ShoppingBag, SquarePen, Utensils, Accessibility } from 'lucide-vue-next'
import { isDelivered } from '~/utils/models'
// The stop screen. The action for this stop — how to get in and where the meal goes —
// sits at the top so it can be read in a glance from the car.
definePageMeta({ role: 'volunteer' })

const store = useStore()
const params = useRoute().params as { shiftId: string; recipientId: string }
const recipient = computed(() => store.recipient(params.recipientId))
const shift = computed(() => store.shift(params.shiftId))
const route = computed(() => store.route(shift.value?.routeID))
const index = computed(() => Math.max(0, route.value?.stopIDs.indexOf(params.recipientId) ?? 0))
const total = computed(() => route.value?.stopIDs.length ?? 0)
const report = computed(() => store.latestReport(params.shiftId, params.recipientId))
const next = computed(() => store.recipient(route.value?.stopIDs[index.value + 1]))
const reportMode = ref<'delivered' | 'problem' | null>(null)
const showSuggest = ref(false)
const hasCommunication = computed(() => !!recipient.value && instructionState(recipient.value, 'communication').type !== 'missing')
const noAnswerMissing = computed(() => !!recipient.value && instructionState(recipient.value, 'noAnswer').type === 'missing')
</script>

<template>
  <div v-if="recipient && shift && route" class="flex flex-col gap-4">
    <PageHeader :title="`Stop ${index + 1} of ${total}`" back="/today" back-label="Today" />

    <div class="flex flex-col gap-2">
      <h1 class="text-[34px] font-bold leading-tight">{{ displayName(recipient) }}</h1>
      <p class="text-xl text-muted">{{ fullAddress(recipient) }}</p>
      <div class="flex flex-wrap gap-2">
        <Pill :text="`${recipient.mealType} × ${recipient.mealCount}`" :icon="ShoppingBag" tone="accent" />
        <Pill v-for="d in recipient.dietaryNotes" :key="d" :text="d" :icon="Utensils" tone="pending" />
      </div>
    </div>

    <ReportStatusCard v-if="report" :report="report" />

    <section class="flex flex-col gap-4 rounded-card border-[1.5px] border-accent/35 bg-card p-[18px]">
      <p class="text-xs font-black uppercase tracking-wide text-accent">Before you get out</p>
      <InstructionView :recipient="recipient" kind="entry" large />
      <hr class="border-line">
      <InstructionView :recipient="recipient" kind="dropOff" large />
    </section>

    <div class="flex gap-2.5">
      <QuickAction title="Directions" :icon="Navigation" :href="directionsLink(recipient)" />
      <QuickAction :title="`Call ${recipient.firstName}`" :icon="Phone" :href="phoneLink(recipient.phone)" />
      <QuickAction title="Coordinator" :icon="ShieldCheck" tone="attention" :href="phoneLink(store.coordinator?.phone)" />
    </div>

    <AppCard>
      <p class="flex items-center gap-2 font-semibold"><component :is="kindInfo.noAnswer.icon" class="size-5" />{{ kindInfo.noAnswer.title }}</p>
      <template v-if="noAnswerMissing">
        <ol class="flex flex-col gap-2.5">
          <li v-for="(step, i) in Program.noAnswerSteps" :key="i" class="flex items-start gap-2.5">
            <span class="flex size-[22px] shrink-0 items-center justify-center rounded-full bg-accent/15 text-xs font-bold text-accent">{{ i + 1 }}</span>{{ step }}
          </li>
        </ol>
        <p class="text-xs text-muted">Program guidance</p>
      </template>
      <InstructionView v-else :recipient="recipient" kind="noAnswer" :show-title="false" />
    </AppCard>

    <AppCard v-if="hasCommunication || recipient.accessibilityNotes.length">
      <p class="flex items-center gap-2 font-semibold"><Info class="size-5" />Good to know</p>
      <InstructionView v-if="hasCommunication" :recipient="recipient" kind="communication" />
      <TagList v-if="recipient.accessibilityNotes.length" :items="recipient.accessibilityNotes" :icon="Accessibility" tone="pending" />
    </AppCard>

    <BigButton kind="secondary" :icon="SquarePen" @click="showSuggest = true">Something's changed? Suggest an update</BigButton>

    <NoteHistory :recipient="recipient" />

    <NuxtLink v-if="next" :to="`/stop/${shift.id}/${next.id}`" replace class="flex items-center gap-3 rounded-card bg-card p-3.5">
      <StopNumber :number="index + 2" :report="store.latestReport(shift.id, next.id)" :size="30" />
      <span class="flex-1"><span class="block text-[11px] font-bold uppercase text-muted">Next stop</span><span class="text-[15px] font-semibold">{{ displayName(next) }} · {{ next.address }}</span></span>
      <ChevronRight class="size-5 text-faint" />
    </NuxtLink>

    <BottomBar v-if="!report || !isDelivered(report.outcome)">
      <div class="flex gap-3">
        <BigButton kind="danger" :icon="AlertTriangle" class="!w-auto basis-[150px]" @click="reportMode = 'problem'">Problem</BigButton>
        <BigButton :icon="CheckCircle2" class="flex-1" @click="reportMode = 'delivered'">Delivered</BigButton>
      </div>
    </BottomBar>

    <ReportOutcomeSheet v-if="reportMode" :shift-id="shift.id" :recipient="recipient" :mode="reportMode" @close="reportMode = null" />
    <SuggestChangeSheet v-if="showSuggest" :recipient="recipient" @close="showSuggest = false" />
  </div>
  <div v-else>
    <PageHeader title="Stop" back="/today" back-label="Today" />
    <EmptyState :icon="MapPinOff" title="Stop not found" />
  </div>
</template>

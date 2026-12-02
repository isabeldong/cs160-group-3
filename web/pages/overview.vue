<script setup lang="ts">
import { coverage, isOpenIssue } from '~/utils/models'
// The coordinator's morning-to-1 PM view: what needs a decision right now comes first
// (volunteers waiting on a problem, routes about to go uncovered), then today's routes.
definePageMeta({ role: 'coordinator' })
const store = useStore()
const now = new Date()
const greeting = `${now.getHours() < 12 ? 'Good morning' : now.getHours() < 17 ? 'Good afternoon' : 'Good evening'}, ${store.currentUser ? firstName(store.currentUser.name) : 'there'}`
const tomorrow = addDays(startOfDay(now), 1)
const today = computed(() => store.shiftsOn(now))
const checkedIn = computed(() => today.value.filter((s) => s.checkedInAt).length)
const problems = computed(() => store.openIssues)
const soonUncovered = computed(() => store.upcomingShifts(2).filter((s) => coverage(s) !== 'covered'))
const assigning = ref<string | null>(null)
const route = (id: string) => store.route(id)
useHead({ title: 'Overview' })
</script>

<template>
  <div class="flex flex-col gap-4">
    <PageHeader :title="greeting">
      <template #trailing><span class="hidden text-sm text-muted sm:inline">{{ longDay(now) }}</span></template>
    </PageHeader>

    <AppCard v-if="!store.routes.length">
      <p class="font-semibold text-highlighted">No routes yet</p>
      <UButton icon="i-lucide-download" label="Load sample data" :loading="store.isWorking" class="self-start" @click="store.loadDemoData()" />
    </AppCard>

    <template v-else>
      <section class="flex flex-col gap-2">
        <SectionTitle title="Needs you now" icon="i-lucide-bell-ring" class="pt-0" />
        <div class="panel divide-y divide-default">
          <p v-if="!problems.length && !soonUncovered.length" class="flex items-center gap-2 px-4 py-3 text-sm text-muted">
            <UIcon name="i-lucide-circle-check" class="size-4 text-success" />Nothing needs attention
          </p>

          <div v-for="r in problems" :key="r.id" class="flex flex-wrap items-start gap-3 px-4 py-3">
            <UIcon :name="outcomeInfo[r.outcome].icon" :class="['mt-0.5 size-5 shrink-0', toneText[outcomeInfo[r.outcome].tone]]" />
            <div class="min-w-0 flex-1">
              <p class="font-medium text-highlighted">{{ store.recipient(r.recipientID) ? displayName(store.recipient(r.recipientID)!) : 'Recipient' }} · {{ outcomeInfo[r.outcome].title }}</p>
              <p class="text-sm text-muted">{{ store.person(r.volunteerID)?.name ?? 'Volunteer' }} · {{ isToday(r.timestamp) ? timeOf(r.timestamp) : `${dayTitle(r.timestamp)}, ${timeOf(r.timestamp)}` }}</p>
              <p v-if="r.note" class="mt-1 text-sm">“{{ r.note }}”</p>
            </div>
            <div class="flex w-full gap-2 pl-8 sm:w-auto sm:pl-0">
              <UButton v-if="phoneLink(store.person(r.volunteerID)?.phone)" :to="phoneLink(store.person(r.volunteerID)?.phone)!" icon="i-lucide-phone"
                :label="`Call ${firstName(store.person(r.volunteerID)!.name)}`" color="neutral" variant="outline" size="sm" />
              <UButton :to="`/follow-ups/${r.id}`" label="Open" trailing-icon="i-lucide-arrow-right" color="neutral" variant="outline" size="sm" />
            </div>
          </div>

          <div v-for="s in soonUncovered" :key="s.id" class="flex flex-wrap items-center gap-3 px-4 py-3">
            <UIcon :name="coverageInfo[coverage(s)].icon" :class="['size-5 shrink-0', toneText[coverageInfo[coverage(s)].tone]]" />
            <div class="min-w-0 flex-1">
              <p class="font-medium text-highlighted">{{ dayTitle(s.date) }} · {{ route(s.routeID) ? routeTitle(route(s.routeID)!) : '' }}</p>
              <p class="text-sm text-muted">
                {{ coverageInfo[coverage(s)].title }}<template v-if="coverage(s) === 'awaitingApproval' && store.person(s.claimantID)"> · {{ store.person(s.claimantID)!.name }} offered to cover</template>
              </p>
            </div>
            <div class="w-full pl-8 sm:w-auto sm:pl-0">
              <UButton v-if="coverage(s) === 'awaitingApproval'" label="Review" icon="i-lucide-list-checks" to="/coverage" color="neutral" variant="outline" size="sm" />
              <UButton v-else :label="s.date < tomorrow ? 'Find someone now' : 'Find someone'" icon="i-lucide-user-plus" size="sm" @click="assigning = s.id" />
            </div>
          </div>
        </div>
      </section>

      <p class="flex items-baseline gap-2 px-1 pt-2">
        <span class="font-serif text-3xl font-semibold tabular-nums text-highlighted">{{ checkedIn }}/{{ today.length }}</span>
        <span class="flex items-center gap-1.5 text-sm text-muted"><UIcon name="i-lucide-user-check" class="size-4" />checked in today</span>
      </p>
      <div class="grid gap-2 sm:grid-cols-3 sm:gap-3">
        <StatTile :value="String(store.shiftsNeedingAttention().length)" label="Uncovered this week" icon="i-lucide-calendar-x" tone="danger" to="/coverage" />
        <StatTile :value="String(store.openIssues.length)" label="Open problems" icon="i-lucide-circle-alert" tone="danger" to="/follow-ups" />
        <StatTile :value="String(store.recipientsNeedingReview.length)" label="Changes to confirm" icon="i-lucide-file-pen-line" tone="attention" to="/follow-ups" />
      </div>

      <SectionTitle title="Today's routes" icon="i-lucide-route" :trailing="`${today.length} route${today.length === 1 ? '' : 's'}`" />
      <TodayRouteCard v-for="shift in today" :key="shift.id" :shift="shift" />
      <p v-if="!today.length" class="text-sm text-muted">No routes scheduled today.</p>

      <template v-if="store.recentFeedback.length">
        <SectionTitle title="Route feedback" icon="i-lucide-message-square-text" />
        <FeedbackCard v-for="shift in store.recentFeedback.slice(0, 3)" :key="shift.id" :shift="shift" />
      </template>
    </template>

    <AssignVolunteerSheet v-if="assigning" :shift-id="assigning" @close="assigning = null" />
  </div>
</template>

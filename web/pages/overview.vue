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
const problemsToday = computed(() => store.openIssues.filter((r) => isToday(r.timestamp)))
const soonUncovered = computed(() => store.upcomingShifts(2).filter((s) => coverage(s) !== 'covered'))
const assigning = ref<string | null>(null)
const route = (id: string) => store.route(id)
</script>

<template>
  <div class="flex flex-col gap-4">
    <PageHeader :title="greeting">
      <template #trailing><span class="text-sm text-muted">{{ longDay(now) }}</span></template>
    </PageHeader>

    <AppCard v-if="!store.routes.length">
      <p class="font-semibold text-highlighted">No routes yet</p>
      <p class="text-sm text-muted">Load the sample data (3 routes, 12 fictional recipients and two weeks of shifts starting today) to try every part of the app.</p>
      <UButton icon="i-lucide-download" label="Load sample data" :loading="store.isWorking" class="self-start" @click="store.loadDemoData()" />
    </AppCard>

    <template v-else>
      <section class="flex flex-col gap-2">
        <h2 class="text-sm font-semibold text-highlighted">Needs you now</h2>
        <div class="panel divide-y divide-default">
          <p v-if="!problemsToday.length && !soonUncovered.length" class="flex items-center gap-2 px-4 py-3 text-sm text-muted">
            <UIcon name="i-lucide-circle-check" class="size-4 text-success" />All calm: no delivery problems today, and every route is covered through tomorrow.
          </p>

          <div v-for="r in problemsToday" :key="r.id" class="flex flex-wrap items-start gap-3 px-4 py-3">
            <UIcon :name="outcomeInfo[r.outcome].icon" :class="['mt-0.5 size-5 shrink-0', toneText[outcomeInfo[r.outcome].tone]]" />
            <div class="min-w-0 flex-1">
              <p class="font-medium text-highlighted">{{ store.recipient(r.recipientID) ? displayName(store.recipient(r.recipientID)!) : 'Recipient' }} · {{ outcomeInfo[r.outcome].title }}</p>
              <p class="text-sm text-muted">{{ store.person(r.volunteerID)?.name ?? 'Volunteer' }} · {{ timeOf(r.timestamp) }}</p>
              <p v-if="r.note" class="mt-1 text-sm">“{{ r.note }}”</p>
            </div>
            <div class="flex gap-2">
              <UButton v-if="phoneLink(store.person(r.volunteerID)?.phone)" :to="phoneLink(store.person(r.volunteerID)?.phone)!" icon="i-lucide-phone"
                :label="`Call ${firstName(store.person(r.volunteerID)!.name)}`" color="neutral" variant="outline" size="sm" />
              <UButton :to="`/follow-ups/${r.id}`" label="Open" color="neutral" variant="outline" size="sm" />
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
            <UButton v-if="coverage(s) === 'awaitingApproval'" label="Review" to="/coverage" color="neutral" variant="outline" size="sm" />
            <UButton v-else :label="s.date < tomorrow ? 'Find someone now' : 'Find someone'" icon="i-lucide-user-plus" size="sm" @click="assigning = s.id" />
          </div>
        </div>
      </section>

      <div class="grid grid-cols-2 gap-3 lg:grid-cols-4">
        <StatTile :value="`${checkedIn}/${today.length}`" label="Checked in today" tone="accent" />
        <StatTile :value="String(store.shiftsNeedingAttention().length)" label="Shifts need coverage (7 days)" tone="danger" to="/coverage" />
        <StatTile :value="String(store.openIssues.length)" label="Open delivery problems" tone="danger" to="/follow-ups" />
        <StatTile :value="String(store.recipientsNeedingReview.length)" label="Instruction changes to confirm" tone="attention" to="/follow-ups" />
      </div>

      <SectionTitle title="Today's routes" :trailing="`${today.length} route${today.length === 1 ? '' : 's'}`" />
      <TodayRouteCard v-for="shift in today" :key="shift.id" :shift="shift" />
      <p v-if="!today.length" class="text-sm text-muted">No routes scheduled today.</p>

      <template v-if="store.recentFeedback.length">
        <SectionTitle title="Route feedback" />
        <FeedbackCard v-for="shift in store.recentFeedback.slice(0, 3)" :key="shift.id" :shift="shift" />
      </template>
    </template>

    <AssignVolunteerSheet v-if="assigning" :shift-id="assigning" @close="assigning = null" />
  </div>
</template>

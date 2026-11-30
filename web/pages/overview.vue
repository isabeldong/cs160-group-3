<script setup lang="ts">
import { BadgeCheck, CalendarX, Download, Map, MessageSquareWarning, UserCheck } from 'lucide-vue-next'
definePageMeta({ role: 'coordinator' })
const store = useStore()
const now = new Date()
const part = now.getHours() < 12 ? 'Good morning' : now.getHours() < 17 ? 'Good afternoon' : 'Good evening'
const today = computed(() => store.shiftsOn(now))
const checkedIn = computed(() => today.value.filter((s) => s.checkedInAt).length)
</script>

<template>
  <div class="flex flex-col gap-4">
    <PageHeader title="Overview" />
    <div>
      <h2 class="text-[22px] font-bold">{{ part }}, {{ store.currentUser ? firstName(store.currentUser.name) : '' }}</h2>
      <p class="text-muted">Here's what needs you today.</p>
    </div>

    <AppCard v-if="!store.routes.length" roomy>
      <p class="flex items-center gap-2 font-semibold"><Map class="size-5" />No routes yet</p>
      <p class="text-[15px] text-muted">Load the demo set — 3 routes, 12 fictional recipients and two weeks of shifts, dated from today — to try every part of the app. You can reset it later from Profile.</p>
      <BigButton :icon="Download" :loading="store.isWorking" @click="store.loadDemoData()">Load demo data</BigButton>
    </AppCard>

    <div class="grid grid-cols-2 gap-3 lg:grid-cols-4">
      <StatTile :value="`${checkedIn}/${today.length}`" label="Checked in today" :icon="UserCheck" tone="accent" />
      <StatTile :value="String(store.shiftsNeedingAttention().length)" label="Shifts need coverage" :icon="CalendarX" tone="danger" to="/coverage" />
      <StatTile :value="String(store.recipientsNeedingReview.length)" label="Changes to confirm" :icon="BadgeCheck" tone="attention" to="/follow-ups" />
      <StatTile :value="String(store.openIssues.length)" label="Delivery problems" :icon="MessageSquareWarning" tone="pending" to="/follow-ups" />
    </div>

    <SectionTitle title="Today's routes" :trailing="longDay(now)" />
    <TodayRouteCard v-for="shift in today" :key="shift.id" :shift="shift" />

    <template v-if="store.recentFeedback.length">
      <SectionTitle title="Route feedback" />
      <FeedbackCard v-for="shift in store.recentFeedback.slice(0, 3)" :key="shift.id" :shift="shift" />
    </template>
  </div>
</template>

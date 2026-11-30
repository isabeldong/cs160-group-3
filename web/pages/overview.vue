<script setup lang="ts">
definePageMeta({ role: 'coordinator' })
const store = useStore()
const now = new Date()
const part = now.getHours() < 12 ? 'Good morning' : now.getHours() < 17 ? 'Good afternoon' : 'Good evening'
const today = computed(() => store.shiftsOn(now))
const checkedIn = computed(() => today.value.filter((s) => s.checkedInAt).length)
</script>

<template>
  <div class="flex flex-col gap-4">
    <PageHeader :title="`${part}, ${store.currentUser ? firstName(store.currentUser.name) : ''}`" />

    <AppCard v-if="!store.routes.length">
      <p class="font-semibold text-highlighted">No routes yet</p>
      <p class="text-sm text-muted">Load the sample data (3 routes, 12 fictional recipients and two weeks of shifts starting today) to try every part of the app. You can reset it later from Profile.</p>
      <UButton icon="i-lucide-download" label="Load sample data" :loading="store.isWorking" class="self-start" @click="store.loadDemoData()" />
    </AppCard>

    <div class="grid grid-cols-2 gap-3 pt-2 lg:grid-cols-4">
      <StatTile :value="`${checkedIn}/${today.length}`" label="Checked in today" icon="i-lucide-user-check" tone="accent" />
      <StatTile :value="String(store.shiftsNeedingAttention().length)" label="Shifts need coverage" icon="i-lucide-calendar-x" tone="danger" to="/coverage" />
      <StatTile :value="String(store.recipientsNeedingReview.length)" label="Changes to confirm" icon="i-lucide-badge-check" tone="attention" to="/follow-ups" />
      <StatTile :value="String(store.openIssues.length)" label="Delivery problems" icon="i-lucide-message-square-warning" tone="pending" to="/follow-ups" />
    </div>

    <SectionTitle title="Today's routes" :trailing="longDay(now)" />
    <TodayRouteCard v-for="shift in today" :key="shift.id" :shift="shift" />

    <template v-if="store.recentFeedback.length">
      <SectionTitle title="Route feedback" />
      <FeedbackCard v-for="shift in store.recentFeedback.slice(0, 3)" :key="shift.id" :shift="shift" />
    </template>
  </div>
</template>

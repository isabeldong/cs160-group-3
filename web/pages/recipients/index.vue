<script setup lang="ts">
definePageMeta({ role: 'coordinator' })
const store = useStore()
const query = ref('')
const onlyReview = ref(false)
const routeFilter = ref<string>('all')
const routeItems = computed(() => [{ label: 'All routes', value: 'all' }, ...store.routes.map((r) => ({ label: routeTitle(r), value: r.id })), { label: 'Not on a route', value: 'none' }])
function inFilter(id: string) {
  if (routeFilter.value === 'all') return true
  const routes = store.routesContaining(id)
  return routeFilter.value === 'none' ? !routes.length : routes.some((r) => r.id === routeFilter.value)
}
const stopOrder = (id: string) => store.route(routeFilter.value)?.stopIDs.indexOf(id) ?? -1
const filtered = computed(() => {
  const q = query.value.trim().toLowerCase()
  return store.recipients
    .filter((r) => !onlyReview.value || needsReview(r))
    .filter((r) => inFilter(r.id))
    .filter((r) => !q || displayName(r).toLowerCase().includes(q) || fullAddress(r).toLowerCase().includes(q))
    .sort((a, b) => (store.route(routeFilter.value) ? stopOrder(a.id) - stopOrder(b.id) : a.firstName.localeCompare(b.firstName)))
})
</script>
<template>
  <div class="flex flex-col gap-4">
    <PageHeader title="Recipients" />
    <div class="flex flex-col gap-2 sm:flex-row">
      <UInput v-model="query" type="search" icon="i-lucide-search" placeholder="Search name or address" aria-label="Search recipients" size="lg" class="flex-1" />
      <USelect v-model="routeFilter" :items="routeItems" aria-label="Route" size="lg" class="sm:w-56" />
    </div>
    <Segmented v-model="onlyReview" label="Filter" :options="[{ value: false, label: `All (${store.recipients.length})` }, { value: true, label: `Needs review (${store.recipientsNeedingReview.length})` }]" />
    <div v-if="filtered.length" class="divide-y divide-default overflow-hidden panel">
      <NuxtLink v-for="r in filtered" :key="r.id" :to="`/recipients/${r.id}`" class="flex items-center gap-2 px-4 py-3 hover:bg-elevated/50">
        <RecipientRow :recipient="r" /><UIcon name="i-lucide-chevron-right" class="size-5 shrink-0 text-dimmed" />
      </NuxtLink>
    </div>
    <EmptyState v-else icon="i-lucide-search" :title="query ? `No results for “${query}”` : 'No recipients'" :description="query ? 'Check the spelling or try a new search.' : undefined" />
  </div>
</template>

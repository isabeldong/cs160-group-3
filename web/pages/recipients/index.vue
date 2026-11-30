<script setup lang="ts">
definePageMeta({ role: 'coordinator' })
const store = useStore()
const query = ref('')
const onlyReview = ref(false)
const filtered = computed(() => {
  const q = query.value.trim().toLowerCase()
  return store.recipients
    .filter((r) => !onlyReview.value || needsReview(r))
    .filter((r) => !q || displayName(r).toLowerCase().includes(q) || fullAddress(r).toLowerCase().includes(q))
    .sort((a, b) => a.firstName.localeCompare(b.firstName))
})
</script>
<template>
  <div class="flex flex-col gap-4">
    <PageHeader title="Recipients" />
    <label class="flex items-center gap-2 rounded-md bg-elevated px-3 py-2">
      <UIcon name="i-lucide-search" class="size-4 text-muted" />
      <input v-model="query" type="search" class="flex-1 bg-transparent text-base outline-none placeholder:text-muted" placeholder="Name or address" aria-label="Search recipients">
    </label>
    <Segmented v-model="onlyReview" label="Filter" :options="[{ value: false, label: 'All' }, { value: true, label: `Needs review (${store.recipientsNeedingReview.length})` }]" />
    <div v-if="filtered.length" class="divide-y divide-default overflow-hidden panel">
      <NuxtLink v-for="r in filtered" :key="r.id" :to="`/recipients/${r.id}`" class="flex items-center gap-2 px-4 py-3 hover:bg-elevated/50">
        <RecipientRow :recipient="r" /><UIcon name="i-lucide-chevron-right" class="size-5 shrink-0 text-dimmed" />
      </NuxtLink>
    </div>
    <EmptyState v-else icon="i-lucide-search" :title="query ? `No results for “${query}”` : 'No recipients'" :description="query ? 'Check the spelling or try a new search.' : undefined" />
  </div>
</template>

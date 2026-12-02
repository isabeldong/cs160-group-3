<script setup lang="ts">
import type { Recipient } from '~/utils/models'
import { stateNeedsReview } from '~/utils/models'
definePageMeta({ role: 'coordinator' })
const store = useStore()
const showResolved = ref(false)
const issues = computed(() => (showResolved.value ? store.resolvedIssues : store.openIssues))
function reviewSummary(r: Recipient) {
  return INSTRUCTION_KINDS.filter((k) => stateNeedsReview(instructionState(r, k))).map((k) => {
    const s = instructionState(r, k)
    return s.type === 'conflict' ? `${kindInfo[k].title}: ${s.notes.length} notes disagree` : `${kindInfo[k].title}: not confirmed`
  }).join(' · ')
}
useHead(() => ({ title: store.openIssues.length ? `Follow-ups (${store.openIssues.length})` : 'Follow-ups' }))
</script>
<template>
  <div class="flex flex-col gap-6">
    <PageHeader title="Follow-ups" />

    <section v-if="store.recipientsNeedingReview.length" class="flex flex-col gap-1.5">
      <h2 class="eyebrow px-1 flex items-center gap-1.5"><UIcon name="i-lucide-file-pen-line" class="size-3.5" />Instruction changes to confirm</h2>
      <div class="divide-y divide-default overflow-hidden panel">
        <NuxtLink v-for="r in store.recipientsNeedingReview" :key="r.id" :to="`/recipients/${r.id}`" class="flex items-center gap-3 px-4 py-3 tappable">
          <UIcon name="i-lucide-badge-check" class="size-5 shrink-0 text-warning" />
          <div class="min-w-0 flex-1"><p class="font-semibold">{{ displayName(r) }}</p><p class="line-clamp-2 text-sm text-muted">{{ reviewSummary(r) }}</p></div>
          <UIcon name="i-lucide-chevron-right" class="size-5 shrink-0 text-dimmed" />
        </NuxtLink>
      </div>
    </section>

    <section class="flex flex-col gap-2">
      <h2 class="eyebrow px-1 flex items-center gap-1.5"><UIcon name="i-lucide-circle-alert" class="size-3.5" />Delivery problems</h2>
      <Segmented v-model="showResolved" label="Status" :options="[{ value: false, label: `Open (${store.openIssues.length})` }, { value: true, label: 'Resolved' }]" />
      <div class="divide-y divide-default overflow-hidden panel">
        <p v-if="!issues.length" class="px-4 py-3 text-muted">{{ showResolved ? 'Nothing resolved yet.' : 'No open delivery problems.' }}</p>
        <NuxtLink v-for="rep in issues" :key="rep.id" :to="`/follow-ups/${rep.id}`" class="flex items-center gap-2 px-4 py-3 tappable">
          <IssueRow :report="rep" /><UIcon name="i-lucide-chevron-right" class="size-5 shrink-0 text-dimmed" />
        </NuxtLink>
      </div>
    </section>
  </div>
</template>

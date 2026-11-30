<script setup lang="ts">
import { BadgeCheck, ChevronRight } from 'lucide-vue-next'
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
</script>
<template>
  <div class="flex flex-col gap-6">
    <PageHeader title="Follow-ups" />

    <section v-if="store.recipientsNeedingReview.length" class="flex flex-col gap-1.5">
      <h2 class="caption-title px-1">Instruction changes to confirm</h2>
      <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
        <NuxtLink v-for="r in store.recipientsNeedingReview" :key="r.id" :to="`/recipients/${r.id}`" class="flex items-center gap-3 px-4 py-3 hover:bg-line/30">
          <IconBadge :icon="BadgeCheck" tone="attention" />
          <div class="min-w-0 flex-1"><p class="font-semibold">{{ displayName(r) }}</p><p class="line-clamp-2 text-[15px] text-muted">{{ reviewSummary(r) }}</p></div>
          <ChevronRight class="size-5 shrink-0 text-faint" />
        </NuxtLink>
      </div>
      <p class="px-1 text-[13px] text-muted">Volunteers see conflicting notes side by side until you confirm one.</p>
    </section>

    <section class="flex flex-col gap-2">
      <h2 class="caption-title px-1">Delivery problems</h2>
      <Segmented v-model="showResolved" label="Status" :options="[{ value: false, label: `Open (${store.openIssues.length})` }, { value: true, label: 'Resolved' }]" />
      <div class="divide-y divide-line overflow-hidden rounded-card bg-card">
        <p v-if="!issues.length" class="px-4 py-3 text-muted">{{ showResolved ? 'Nothing resolved yet.' : 'No open delivery problems.' }}</p>
        <NuxtLink v-for="rep in issues" :key="rep.id" :to="`/follow-ups/${rep.id}`" class="flex items-center gap-2 px-4 py-3 hover:bg-line/30">
          <IssueRow :report="rep" /><ChevronRight class="size-5 shrink-0 text-faint" />
        </NuxtLink>
      </div>
    </section>
  </div>
</template>

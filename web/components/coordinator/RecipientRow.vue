<script setup lang="ts">
import { AlertTriangle } from 'lucide-vue-next'
import type { Recipient } from '~/utils/models'
defineProps<{ recipient: Recipient }>()
const store = useStore()
</script>
<template>
  <div class="flex min-w-0 flex-1 items-center gap-3">
    <Avatar :initials="recipient.firstName.slice(0, 1) + recipient.lastInitial" tone="gray" />
    <div class="flex min-w-0 flex-col gap-1">
      <span class="font-semibold">{{ displayName(recipient) }}</span>
      <span class="truncate text-[15px] text-muted">{{ fullAddress(recipient) }}</span>
      <span class="flex flex-wrap gap-1.5">
        <Pill v-for="r in store.routesContaining(recipient.id)" :key="r.id" :text="routeName(r)" tone="accent" />
        <Pill v-if="needsReview(recipient)" text="Needs review" :icon="AlertTriangle" tone="attention" />
      </span>
    </div>
  </div>
</template>

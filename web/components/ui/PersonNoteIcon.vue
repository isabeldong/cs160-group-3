<script setup lang="ts">
import type { Person } from '~/utils/models'
// A small icon beside a volunteer's name when they've left a note (e.g. a bike for "Bikes"); hover or focus for the note.
defineProps<{ person: Person }>()
</script>
<template>
  <UTooltip v-if="person.availabilityNote" :text="person.availabilityNote" :delay-duration="100">
    <button type="button" class="inline-flex shrink-0 cursor-help items-center text-muted" :aria-label="person.availabilityNote">
      <UIcon :name="noteIcon(person.availabilityNote)" class="size-4" />
    </button>
  </UTooltip>
</template>

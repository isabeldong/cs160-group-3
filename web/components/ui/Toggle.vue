<script setup lang="ts">
const model = defineModel<boolean>({ required: true })
</script>
<template>
  <label class="flex cursor-pointer items-center justify-between gap-3">
    <span class="min-w-0 flex-1"><slot /></span>
    <USwitch v-model="model" size="lg" />
  </label>
</template>

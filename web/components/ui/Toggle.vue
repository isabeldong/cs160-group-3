<script setup lang="ts">
const model = defineModel<boolean>({ required: true })
</script>
<template>
  <label class="flex cursor-pointer items-center justify-between gap-3">
    <span class="min-w-0 flex-1"><slot /></span>
    <button type="button" role="switch" :aria-checked="model"
      :class="['relative h-[31px] w-[51px] shrink-0 rounded-full transition-colors', model ? 'bg-accent' : 'bg-line']" @click="model = !model">
      <span :class="['absolute top-0.5 size-[27px] rounded-full bg-white shadow transition-transform', model ? 'translate-x-[22px]' : 'translate-x-0.5']" />
    </button>
  </label>
</template>

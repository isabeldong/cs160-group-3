<script setup lang="ts" generic="T extends string | number | boolean">
defineProps<{ options: { value: T; label: string }[]; label?: string }>()
const model = defineModel<T>({ required: true })
</script>
<template>
  <div class="flex rounded-[9px] bg-line/70 p-0.5" role="radiogroup" :aria-label="label">
    <button v-for="o in options" :key="String(o.value)" type="button" role="radio" :aria-checked="model === o.value"
      :class="['flex-1 rounded-[7px] px-2 py-1.5 text-[13px] font-semibold transition', model === o.value ? 'bg-card shadow-sm' : 'text-ink/80']"
      @click="model = o.value">{{ o.label }}</button>
  </div>
</template>

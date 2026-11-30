<script setup lang="ts" generic="T extends string | number | boolean">
const props = defineProps<{ options: { value: T; label: string }[]; label?: string }>()
const model = defineModel<T>({ required: true })
const items = computed(() => props.options.map((o) => ({ label: o.label, value: String(o.value) })))
function pick(v: string | number) {
  const o = props.options.find((x) => String(x.value) === String(v))
  if (o) model.value = o.value
}
</script>
<template>
  <UTabs :items="items" :model-value="String(model)" :content="false" size="sm" color="neutral" :aria-label="label" class="w-full"
    :ui="{ list: 'bg-elevated', indicator: 'bg-card shadow-xs ring ring-default', trigger: 'data-[state=active]:text-highlighted' }"
    @update:model-value="pick" />
</template>

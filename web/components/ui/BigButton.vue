<script setup lang="ts">
// Full-width primary action, tall enough to hit with a thumb while carrying a bag.
const props = withDefaults(defineProps<{
  kind?: 'primary' | 'secondary' | 'danger'; icon?: string; loading?: boolean; disabled?: boolean
  to?: string; type?: 'button' | 'submit'
}>(), { kind: 'primary', type: 'button', icon: undefined, to: undefined })
const look = computed(() => ({
  primary: { color: 'primary', variant: 'solid' },
  secondary: { color: 'neutral', variant: 'outline' },
  danger: { color: 'error', variant: 'soft' },
} as const)[props.kind])
</script>
<template>
  <UButton :to="to" :type="to ? undefined : type" :icon="icon" :loading="loading" :disabled="disabled" size="xl" block
    :color="look.color" :variant="look.variant" class="min-h-12 justify-center"><slot /></UButton>
</template>

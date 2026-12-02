<script setup lang="ts">
withDefaults(defineProps<{ size?: 'sm' | 'lg' }>(), { size: 'sm' })
</script>
<template>
  <span class="inline-flex items-center gap-2.5">
    <span :class="['inline-flex shrink-0 items-center justify-center rounded-full bg-brown-700 text-brown-50', size === 'lg' ? 'size-12' : 'size-8']" aria-hidden="true">
      <UIcon name="i-lucide-heart-handshake" :class="size === 'lg' ? 'size-6' : 'size-4'" />
    </span>
    <span :class="['font-serif font-bold leading-tight text-highlighted', size === 'lg' ? 'text-lg' : 'text-sm']">Meals on Wheels <span class="font-normal italic text-muted">Helper</span></span>
  </span>
</template>

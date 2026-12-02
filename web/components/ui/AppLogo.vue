<script setup lang="ts">
withDefaults(defineProps<{ size?: 'sm' | 'lg' }>(), { size: 'sm' })
</script>
<template>
  <span class="inline-flex items-center gap-2.5">
    <span :class="['inline-flex shrink-0 items-center justify-center rounded-md bg-brown-700 text-white', size === 'lg' ? 'size-11' : 'size-8']" aria-hidden="true">
      <UIcon name="i-ph-bowl-steam-fill" :class="size === 'lg' ? 'size-7' : 'size-5'" />
    </span>
    <span :class="['font-serif font-semibold leading-tight text-highlighted', size === 'lg' ? 'text-xl' : 'text-base']">Meals on Wheels <span class="font-normal text-muted">Helper</span></span>
  </span>
</template>

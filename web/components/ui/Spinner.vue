<script setup lang="ts">
import { Loader2 } from 'lucide-vue-next'
defineProps<{ size?: string }>()
</script>
<template><Loader2 :class="['animate-spin', size ?? 'size-5']" aria-label="Loading" /></template>

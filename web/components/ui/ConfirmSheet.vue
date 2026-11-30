<script setup lang="ts">
// confirmationDialog equivalent.
defineProps<{ title: string; message?: string; confirmLabel: string; destructive?: boolean }>()
const emit = defineEmits<{ close: []; confirm: [] }>()
</script>
<template>
  <Sheet :cancel-label="null" @close="emit('close')">
    <div class="flex flex-col gap-3 pt-1 text-center">
      <h2 class="text-[17px] font-semibold">{{ title }}</h2>
      <p v-if="message" class="text-[15px] text-muted">{{ message }}</p>
      <BigButton :kind="destructive ? 'danger' : 'primary'" class="mt-2" @click="emit('confirm')">{{ confirmLabel }}</BigButton>
      <BigButton kind="secondary" @click="emit('close')">Cancel</BigButton>
    </div>
  </Sheet>
</template>

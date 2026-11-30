<script setup lang="ts">
defineProps<{ title: string; message?: string; confirmLabel: string; destructive?: boolean }>()
const emit = defineEmits<{ close: []; confirm: [] }>()
const open = ref(true)
</script>
<template>
  <UModal v-model:open="open" :title="title" :description="message" @after:leave="emit('close')">
    <template #footer>
      <div class="flex w-full justify-end gap-2">
        <UButton color="neutral" variant="ghost" label="Cancel" @click="open = false" />
        <UButton :color="destructive ? 'error' : 'primary'" :label="confirmLabel" @click="emit('confirm')" />
      </div>
    </template>
  </UModal>
</template>

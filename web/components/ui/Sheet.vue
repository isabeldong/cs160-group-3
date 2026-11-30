<script setup lang="ts">
// A modal dialog. Mount it with v-if; it opens on mount and emits `close` once it has
// animated out (close button, Escape, outside click, or the cancel button).
const props = withDefaults(defineProps<{
  title?: string; cancelLabel?: string | null; actionLabel?: string | null; actionDisabled?: boolean
  /** Escape and outside clicks don't close it (e.g. unsaved drafts). */
  locked?: boolean; size?: 'md' | 'lg'
}>(), { title: undefined, cancelLabel: 'Cancel', actionLabel: null, size: 'md' })
const emit = defineEmits<{ close: []; action: [] }>()
const open = ref(true)
const slots = useSlots()
const hasFooter = computed(() => !!slots.footer || !!props.actionLabel)
</script>

<template>
  <UModal v-model:open="open" :title="title ?? ''" :dismissible="!locked"
    :ui="{ content: size === 'lg' ? 'sm:max-w-2xl' : 'sm:max-w-lg', header: title ? undefined : 'hidden', footer: 'flex-col items-stretch' }"
    @after:leave="emit('close')">
    <template #body>
      <slot />
    </template>
    <template v-if="hasFooter" #footer>
      <slot name="footer">
        <div class="flex justify-end gap-2">
          <UButton v-if="cancelLabel" color="neutral" variant="ghost" :label="cancelLabel" @click="open = false" />
          <UButton :label="actionLabel ?? ''" :disabled="actionDisabled" @click="emit('action')" />
        </div>
      </slot>
    </template>
  </UModal>
</template>

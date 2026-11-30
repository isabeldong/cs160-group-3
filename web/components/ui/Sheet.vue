<script lang="ts">
// Open sheets across the app, so page scrolling is locked while any is open.
let openSheets = 0
</script>

<script setup lang="ts">
// A modal sheet: slides up from the bottom on phones, a centered dialog on larger screens.
// Mount it with v-if; it opens on mount and emits `close` (Escape, backdrop, Cancel).
// Built on <dialog> for focus trapping and the top layer.
const props = withDefaults(defineProps<{
  title?: string; cancelLabel?: string | null; actionLabel?: string | null; actionDisabled?: boolean
  /** Like interactiveDismissDisabled: Escape and backdrop clicks don't close it. */
  locked?: boolean; size?: 'md' | 'lg'
}>(), { cancelLabel: 'Cancel', actionLabel: null, size: 'md' })
const emit = defineEmits<{ close: []; action: [] }>()

const el = ref<HTMLDialogElement | null>(null)
onMounted(() => {
  el.value?.showModal()
  if (openSheets++ === 0) document.documentElement.style.overflow = 'hidden'
})
onBeforeUnmount(() => {
  if (--openSheets === 0) document.documentElement.style.overflow = ''
})
function onCancel(e: Event) {
  e.preventDefault()
  if (!props.locked) emit('close')
}
function onBackdrop(e: MouseEvent) {
  if (e.target === el.value && !props.locked) emit('close')
}
</script>

<template>
  <Teleport to="body">
    <dialog ref="el" :aria-label="title"
      :class="['sheet m-0 mt-auto flex max-h-[92dvh] w-full max-w-full flex-col overflow-hidden rounded-t-[20px] bg-surface p-0 text-ink shadow-2xl backdrop:bg-black/40 sm:m-auto sm:max-h-[85dvh] sm:rounded-[20px]',
        size === 'lg' ? 'sm:max-w-2xl' : 'sm:max-w-lg']"
      @cancel="onCancel" @click="onBackdrop">
      <header class="relative flex min-h-14 shrink-0 items-center justify-between gap-2 px-4">
        <button v-if="cancelLabel" type="button" class="z-10 text-[17px] text-accent" @click="emit('close')">{{ cancelLabel }}</button>
        <span v-else />
        <h2 v-if="title" class="pointer-events-none absolute inset-x-24 truncate text-center text-[17px] font-semibold">{{ title }}</h2>
        <button v-if="actionLabel" type="button" class="z-10 text-[17px] font-semibold text-accent disabled:opacity-40" :disabled="actionDisabled" @click="emit('action')">{{ actionLabel }}</button>
        <span v-else />
      </header>
      <div class="min-h-0 flex-1 overflow-y-auto overscroll-contain px-4 pb-4">
        <slot />
      </div>
      <footer v-if="$slots.footer" class="shrink-0 border-t border-line bg-card/80 px-4 pb-[max(1rem,env(safe-area-inset-bottom))] pt-3 backdrop-blur">
        <slot name="footer" />
      </footer>
    </dialog>
  </Teleport>
</template>

<style scoped>
.sheet[open] { animation: sheet-in 0.22s ease-out; }
@keyframes sheet-in { from { transform: translateY(24px); opacity: 0; } }
@media (prefers-reduced-motion: reduce) { .sheet[open] { animation: none; } }
</style>

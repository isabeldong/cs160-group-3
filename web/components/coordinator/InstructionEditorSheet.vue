<script setup lang="ts">
import type { InstructionKind } from '~/utils/models'
import type { Drafts } from '~/utils/drafter'
import type { DraftResponse } from '~/server/api/draft.post'
// Speak or type a rough update → AI drafts short instructions → the coordinator edits and
// confirms. Nothing reaches volunteers unreviewed.
const props = defineProps<{ recipientId: string; initialKind: InstructionKind | null }>()
const emit = defineEmits<{ close: [] }>()
const store = useStore()
const r = computed(() => store.recipient(props.recipientId))

const rawNote = ref('')
const drafts = ref<Drafts>({})
const aiKinds = ref(new Set<InstructionKind>())
const isDrafting = ref(false)
const usedModel = ref<boolean | null>(null)
const speech = useSpeech((text) => (rawNote.value = text))

function currentText(kind: InstructionKind): string | null {
  if (!r.value) return null
  const s = instructionState(r.value, kind)
  if (s.type === 'confirmed' || s.type === 'unconfirmed') return s.note.text
  if (s.type === 'conflict') return s.notes[s.notes.length - 1]!.text
  return null
}
if (props.initialKind) drafts.value[props.initialKind] = currentText(props.initialKind) ?? ''

const draftKinds = computed(() => INSTRUCTION_KINDS.filter((k) => drafts.value[k] !== undefined))
const missingKinds = computed(() => INSTRUCTION_KINDS.filter((k) => drafts.value[k] === undefined))
const publishable = computed(() => INSTRUCTION_KINDS.flatMap((kind) => {
  const text = drafts.value[kind]?.trim()
  if (!text || !r.value) return []
  const s = instructionState(r.value, kind)
  if (s.type === 'confirmed' && s.note.text === text && s.note.confirmedBy) return []
  return [{ kind, text }]
}))
const replaces = (kind: InstructionKind) => {
  if (!r.value) return null
  const s = instructionState(r.value, kind)
  return s.type === 'confirmed' && s.note.text !== drafts.value[kind] ? s.note.text : null
}

function toggleRecording() {
  if (speech.isRecording.value) speech.stop()
  else speech.start(rawNote.value.trim())
}

async function runDraft() {
  if (!r.value) return
  speech.stop()
  isDrafting.value = true
  let result: DraftResponse
  try {
    const { data } = await useSupabase().auth.getSession()
    result = await $fetch<DraftResponse>('/api/draft', {
      method: 'POST',
      body: { note: rawNote.value, recipientName: r.value.firstName },
      headers: { Authorization: `Bearer ${data.session?.access_token ?? ''}` },
    })
  } catch {
    // Offline or the function is unavailable: split the note with the same rules locally.
    result = { drafts: heuristicDraft(rawNote.value), usedModel: false }
  }
  for (const [kind, text] of Object.entries(result.drafts) as [InstructionKind, string][]) {
    drafts.value[kind] = text
    aiKinds.value.add(kind)
  }
  usedModel.value = result.usedModel
  isDrafting.value = false
}

function remove(kind: InstructionKind) {
  delete drafts.value[kind]
  aiKinds.value.delete(kind)
}

function publish() {
  if (!r.value) return
  const name = store.currentUser?.name ?? 'Coordinator'
  const original = rawNote.value.trim()
  for (const { kind, text } of publishable.value) {
    const fromAI = aiKinds.value.has(kind)
    store.publish(r.value.id, kind, text, fromAI ? 'aiDraft' : 'coordinator', fromAI && original ? original : null, name)
  }
  emit('close')
}

</script>

<template>
  <Sheet v-if="r" :title="initialKind ? kindInfo[initialKind].title : `Update ${r.firstName}'s record`" size="lg" :locked="draftKinds.length > 0" @close="emit('close')">
    <div class="flex flex-col gap-5 pt-1">
      <AppCard roomy>
        <p class="font-semibold">{{ initialKind ? 'Describe the change (optional)' : 'What changed?' }}</p>
        <p class="text-sm text-muted">Speak or type a rough note — e.g. “Rosa's daughter called, front door's locked now, use the side door by the mailboxes and leave it on the mat.”</p>
        <div class="flex items-center gap-4">
          <button type="button" :aria-label="speech.isRecording.value ? 'Stop recording' : 'Record a voice note'"
            :class="['relative flex size-14 shrink-0 items-center justify-center rounded-full text-inverted', speech.isRecording.value ? 'bg-error' : 'bg-primary']"
            @click="toggleRecording">
            <span v-if="speech.isRecording.value" class="absolute -inset-[7px] animate-ping rounded-full border-[6px] border-error/40" />
            <UIcon name="i-lucide-square" v-if="speech.isRecording.value" class="size-6 fill-current" /><UIcon name="i-lucide-mic" v-else class="size-7" />
          </button>
          <div>
            <p class="text-sm font-semibold">{{ speech.isRecording.value ? 'Listening…' : 'Tap to speak' }}</p>
            <p class="text-xs text-muted">{{ speech.supported ? 'Transcribed by your browser' : "Your browser can't transcribe — type instead" }}</p>
          </div>
        </div>
        <p v-if="speech.errorMessage.value" class="flex items-center gap-1.5 text-xs text-warning"><UIcon name="i-lucide-circle-alert" class="size-4 shrink-0" />{{ speech.errorMessage.value }}</p>
        <UTextarea v-model="rawNote" :rows="4" placeholder="Or type the note here" autoresize class="w-full" />
        <BigButton kind="secondary" icon="i-lucide-sparkles" :loading="isDrafting" :disabled="!rawNote.trim()" @click="runDraft">Draft instructions</BigButton>
      </AppCard>

      <section v-if="draftKinds.length" class="flex flex-col gap-3">
        <h3 class="text-xl font-semibold">Review before publishing</h3>
        <p v-if="usedModel !== null" class="flex items-start gap-1.5 text-xs text-muted">
          <UIcon :name="usedModel ? 'i-lucide-sparkles' : 'i-lucide-list-checks'" class="mt-0.5 size-4 shrink-0" />
          {{ usedModel ? 'Drafted with AI. Check every detail — codes and locations especially.' : "AI drafting isn't available, so the note was split into sections with basic rules. Edit as needed." }}
        </p>
        <div v-for="kind in draftKinds" :key="kind"
          :class="['panel flex flex-col gap-2 p-4', aiKinds.has(kind) ? 'border-l-4 border-l-info' : '']">
          <div class="flex items-center gap-2">
            <p class="flex items-center gap-2 font-semibold"><UIcon :name="kindInfo[kind].icon" class="size-5" />{{ kindInfo[kind].title }}</p>
            <Pill v-if="aiKinds.has(kind)" text="AI draft" icon="i-lucide-sparkles" tone="pending" />
            <UButton icon="i-lucide-x" :aria-label="`Remove ${kindInfo[kind].title}`" color="neutral" variant="ghost" size="sm" class="ml-auto" @click="remove(kind)" />
          </div>
          <p v-if="replaces(kind)" class="text-xs text-muted line-through">Replaces: {{ replaces(kind) }}</p>
          <UTextarea v-model="drafts[kind]" :rows="3" :aria-label="kindInfo[kind].title" autoresize class="w-full" />
        </div>
      </section>

      <UDropdownMenu v-if="missingKinds.length" :items="missingKinds.map((k) => ({ label: kindInfo[k].title, icon: kindInfo[k].icon, onSelect: () => (drafts[k] = currentText(k) ?? '') }))">
        <UButton icon="i-lucide-square-pen" label="Write an instruction directly" color="neutral" variant="outline" trailing-icon="i-lucide-chevron-down" class="self-start" />
      </UDropdownMenu>
    </div>

    <template #footer>
      <div class="flex flex-col gap-1.5">
        <BigButton icon="i-lucide-badge-check" :disabled="!publishable.length" @click="publish">Confirm &amp; publish</BigButton>
        <p class="text-center text-xs text-muted">Volunteers on {{ store.routesContaining(r.id).map(routeName).join(', ') || 'this route' }} see this the next time they open the stop.</p>
      </div>
    </template>
  </Sheet>
</template>

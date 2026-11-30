<script setup lang="ts">
import { AlertCircle, BadgeCheck, ListChecks, Mic, Sparkles, Square, SquarePen, XCircle } from 'lucide-vue-next'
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

const addKind = ref<InstructionKind | ''>('')
watch(addKind, (k) => {
  if (k) drafts.value[k] = currentText(k) ?? ''
  addKind.value = ''
})
</script>

<template>
  <Sheet v-if="r" :title="initialKind ? kindInfo[initialKind].title : `Update ${r.firstName}'s record`" size="lg" :locked="draftKinds.length > 0" @close="emit('close')">
    <div class="flex flex-col gap-5 pt-1">
      <AppCard roomy>
        <p class="font-semibold">{{ initialKind ? 'Describe the change (optional)' : 'What changed?' }}</p>
        <p class="text-[15px] text-muted">Speak or type a rough note — e.g. “Rosa's daughter called, front door's locked now, use the side door by the mailboxes and leave it on the mat.”</p>
        <div class="flex items-center gap-4">
          <button type="button" :aria-label="speech.isRecording.value ? 'Stop recording' : 'Record a voice note'"
            :class="['relative flex size-16 shrink-0 items-center justify-center rounded-full text-white', speech.isRecording.value ? 'bg-danger' : 'bg-accent']"
            @click="toggleRecording">
            <span v-if="speech.isRecording.value" class="absolute -inset-[7px] animate-ping rounded-full border-[6px] border-danger/40" />
            <Square v-if="speech.isRecording.value" class="size-6 fill-current" /><Mic v-else class="size-7" />
          </button>
          <div>
            <p class="text-[15px] font-semibold">{{ speech.isRecording.value ? 'Listening…' : 'Tap to speak' }}</p>
            <p class="text-xs text-muted">{{ speech.supported ? 'Transcribed by your browser' : "Your browser can't transcribe — type instead" }}</p>
          </div>
        </div>
        <p v-if="speech.errorMessage.value" class="flex items-center gap-1.5 text-[13px] text-attention"><AlertCircle class="size-4 shrink-0" />{{ speech.errorMessage.value }}</p>
        <textarea v-model="rawNote" rows="4" class="field-inset resize-y" placeholder="Or type the note here" />
        <BigButton kind="secondary" :icon="Sparkles" :loading="isDrafting" :disabled="!rawNote.trim()" @click="runDraft">Draft instructions</BigButton>
      </AppCard>

      <section v-if="draftKinds.length" class="flex flex-col gap-3">
        <h3 class="text-xl font-bold">Review before publishing</h3>
        <p v-if="usedModel !== null" class="flex items-start gap-1.5 text-[13px] text-muted">
          <component :is="usedModel ? Sparkles : ListChecks" class="mt-0.5 size-4 shrink-0" />
          {{ usedModel ? 'Drafted with AI. Check every detail — codes and locations especially.' : "AI drafting isn't available, so the note was split into sections with basic rules. Edit as needed." }}
        </p>
        <div v-for="kind in draftKinds" :key="kind"
          :class="['flex flex-col gap-2 rounded-card border-[1.5px] bg-card p-4', aiKinds.has(kind) ? 'border-pending/40' : 'border-transparent']">
          <div class="flex items-center gap-2">
            <p class="flex items-center gap-2 font-semibold"><component :is="kindInfo[kind].icon" class="size-5" />{{ kindInfo[kind].title }}</p>
            <Pill v-if="aiKinds.has(kind)" text="AI draft" :icon="Sparkles" tone="pending" />
            <button type="button" class="ml-auto text-faint hover:text-muted" :aria-label="`Remove ${kindInfo[kind].title}`" @click="remove(kind)"><XCircle class="size-6" /></button>
          </div>
          <p v-if="replaces(kind)" class="text-xs text-muted line-through">Replaces: {{ replaces(kind) }}</p>
          <textarea v-model="drafts[kind]" rows="3" class="field-inset resize-y" :aria-label="kindInfo[kind].title" />
        </div>
      </section>

      <label v-if="missingKinds.length" class="flex items-center gap-2 self-start text-[15px] font-semibold text-accent">
        <SquarePen class="size-4" />
        <select v-model="addKind" class="cursor-pointer bg-transparent text-accent" aria-label="Write an instruction directly">
          <option value="" disabled>Write an instruction directly</option>
          <option v-for="k in missingKinds" :key="k" :value="k">{{ kindInfo[k].title }}</option>
        </select>
      </label>
    </div>

    <template #footer>
      <div class="flex flex-col gap-1.5">
        <BigButton :icon="BadgeCheck" :disabled="!publishable.length" @click="publish">Confirm &amp; publish</BigButton>
        <p class="text-center text-xs text-muted">Volunteers on {{ store.routesContaining(r.id).map(routeName).join(', ') || 'this route' }} see this the next time they open the stop.</p>
      </div>
    </template>
  </Sheet>
</template>

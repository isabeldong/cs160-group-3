// Turns a coordinator's rough or spoken note into short draft instructions — the web
// counterpart of InstructionDrafter.swift (which uses Apple's on-device model). Drafts
// are never published on their own: the coordinator edits and confirms them in the app.
//
// Uses a model through OpenRouter when OPENROUTER_API_KEY is set; otherwise (or if the call
// fails) falls back to the same rules-based drafter the iOS app uses.
import { createClient } from '@supabase/supabase-js'
import { z } from 'zod'
import { heuristicDraft, type Drafts } from '../../utils/drafter'

const Body = z.object({
  note: z.string().trim().min(1).max(4000),
  recipientName: z.string().trim().max(100).default(''),
})

const KINDS = ['entry', 'dropOff', 'communication', 'noAnswer'] as const

const DESCRIPTIONS: Record<(typeof KINDS)[number], string> = {
  entry: 'How the volunteer gets into the building or property: which entrance, gate, door code, buzzer, or key. Empty string if not mentioned.',
  dropOff: 'Where and how to leave or hand off the meal. Empty string if not mentioned.',
  communication: 'How to communicate with the recipient at the door: knocking, calling ahead, hearing, language. Empty string if not mentioned.',
  noAnswer: 'What the volunteer should do if the recipient does not answer. Empty string if not mentioned.',
}

const Instructions = z.object(Object.fromEntries(KINDS.map((k) => [k, z.string()])) as Record<(typeof KINDS)[number], z.ZodString>)

const SCHEMA = {
  type: 'object',
  properties: Object.fromEntries(KINDS.map((k) => [k, { type: 'string', description: DESCRIPTIONS[k] }])),
  required: [...KINDS],
  additionalProperties: false,
}

const SYSTEM = `You help a Meals on Wheels coordinator turn a rough spoken note about one recipient into short, plain delivery instructions that a volunteer can read in a few seconds.
Use only facts stated in the note. Never invent door codes, locations, names, or steps.
Write each instruction as one or two short imperative sentences.
Use an empty string for anything the note does not mention.
Reply with only the JSON object.`

export interface DraftResponse {
  drafts: Drafts
  /** true when the model drafted it; false when the rules-based fallback did. */
  usedModel: boolean
}

/** Only signed-in coordinators may use the model (it spends the deployment's API credits). */
async function requireCoordinator(authorization: string | undefined) {
  const token = authorization?.match(/^Bearer (.+)$/)?.[1]
  if (!token) throw createError({ statusCode: 401, statusMessage: 'Sign in first.' })
  const { supabaseUrl, supabaseKey } = useRuntimeConfig().public
  const supabase = createClient(supabaseUrl, supabaseKey, {
    global: { headers: { Authorization: `Bearer ${token}` } },
    auth: { persistSession: false, autoRefreshToken: false },
  })
  const { data, error } = await supabase.rpc('is_coordinator')
  if (error || data !== true) throw createError({ statusCode: 403, statusMessage: 'Only coordinators can draft instructions.' })
}

interface ChatCompletion { choices?: { message?: { content?: string | null } }[] }

async function draftWithModel(apiKey: string, model: string, note: string, recipientName: string): Promise<Drafts | null> {
  const res = await $fetch<ChatCompletion>('https://openrouter.ai/api/v1/chat/completions', {
    method: 'POST',
    timeout: 30_000,
    headers: { Authorization: `Bearer ${apiKey}`, 'X-Title': 'Meals on Wheels Helper' },
    body: {
      model,
      max_tokens: 2000,
      messages: [
        { role: 'system', content: SYSTEM },
        { role: 'user', content: `Recipient: ${recipientName || 'unknown'}\nCoordinator's note: ${note}` },
      ],
      response_format: { type: 'json_schema', json_schema: { name: 'instructions', strict: true, schema: SCHEMA } },
      // Only route to providers that honour the JSON schema.
      provider: { require_parameters: true },
    },
  })
  const content = res.choices?.[0]?.message?.content
  if (!content) return null
  // Some providers wrap JSON in a code fence even when asked not to.
  const json = content.trim().replace(/^```(?:json)?\s*|\s*```$/g, '')
  const parsed = Instructions.safeParse(JSON.parse(json))
  if (!parsed.success) return null
  const drafts: Drafts = {}
  for (const kind of KINDS) {
    const text = parsed.data[kind].trim()
    if (text) drafts[kind] = text
  }
  return Object.keys(drafts).length ? drafts : null
}

export default defineEventHandler(async (event): Promise<DraftResponse> => {
  const body = await readValidatedBody(event, Body.parse)
  await requireCoordinator(getHeader(event, 'authorization'))

  const config = useRuntimeConfig(event)
  const apiKey = config.openrouterApiKey || process.env.OPENROUTER_API_KEY
  if (!apiKey) return { drafts: heuristicDraft(body.note), usedModel: false }

  try {
    const model = config.openrouterModel || process.env.OPENROUTER_MODEL || 'anthropic/claude-opus-5.5'
    const drafts = await draftWithModel(apiKey, model, body.note, body.recipientName)
    if (drafts) return { drafts, usedModel: true }
  } catch (error) {
    const status = (error as { statusCode?: number }).statusCode
    console.error(`Draft model error${status ? ` ${status}` : ''}:`, (error as Error).message)
  }
  return { drafts: heuristicDraft(body.note), usedModel: false }
})

// Turns a coordinator's rough or spoken note into short draft instructions — the web
// counterpart of InstructionDrafter.swift (which uses Apple's on-device model). Drafts
// are never published on their own: the coordinator edits and confirms them in the app.
//
// Uses Claude when ANTHROPIC_API_KEY is set; otherwise (or if the call fails) falls back
// to the same rules-based drafter the iOS app uses.
import Anthropic from '@anthropic-ai/sdk'
import { betaZodOutputFormat } from '@anthropic-ai/sdk/helpers/beta/zod'
import { createClient } from '@supabase/supabase-js'
import { z } from 'zod'
import { heuristicDraft, type Drafts } from '../../utils/drafter'

const Body = z.object({
  note: z.string().trim().min(1).max(4000),
  recipientName: z.string().trim().max(100).default(''),
})

const Instructions = z.object({
  entry: z.string().describe('How the volunteer gets into the building or property: which entrance, gate, door code, buzzer, or key. Empty string if not mentioned.'),
  dropOff: z.string().describe('Where and how to leave or hand off the meal. Empty string if not mentioned.'),
  communication: z.string().describe('How to communicate with the recipient at the door: knocking, calling ahead, hearing, language. Empty string if not mentioned.'),
  noAnswer: z.string().describe('What the volunteer should do if the recipient does not answer. Empty string if not mentioned.'),
})

const SYSTEM = `You help a Meals on Wheels coordinator turn a rough spoken note about one recipient into short, plain delivery instructions that a volunteer can read in a few seconds.
Use only facts stated in the note. Never invent door codes, locations, names, or steps.
Write each instruction as one or two short imperative sentences.
Use an empty string for anything the note does not mention.`

export interface DraftResponse {
  drafts: Drafts
  /** true when Claude drafted it; false when the rules-based fallback did. */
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

export default defineEventHandler(async (event): Promise<DraftResponse> => {
  const body = await readValidatedBody(event, Body.parse)
  await requireCoordinator(getHeader(event, 'authorization'))

  const apiKey = useRuntimeConfig(event).anthropicApiKey || process.env.ANTHROPIC_API_KEY
  if (!apiKey) return { drafts: heuristicDraft(body.note), usedModel: false }

  try {
    const client = new Anthropic({ apiKey })
    const response = await client.beta.messages.parse({
      model: 'claude-opus-5-5',
      max_tokens: 16000,
      // A short extraction task: low effort keeps it quick for someone at a desk or on the phone.
      output_config: { effort: 'low', format: betaZodOutputFormat(Instructions) },
      // If a safety classifier declines, the API retries on a fallback model in the same call.
      betas: ['server-side-fallback-2026-07-01'],
      fallbacks: 'default',
      system: SYSTEM,
      messages: [{ role: 'user', content: `Recipient: ${body.recipientName || 'unknown'}\nCoordinator's note: ${body.note}` }],
    })
    const parsed = response.stop_reason === 'refusal' ? null : response.parsed_output
    if (parsed) {
      const drafts: Drafts = {}
      for (const kind of ['entry', 'dropOff', 'communication', 'noAnswer'] as const) {
        const text = parsed[kind].trim()
        if (text) drafts[kind] = text
      }
      if (Object.keys(drafts).length) return { drafts, usedModel: true }
    }
  } catch (error) {
    if (error instanceof Anthropic.APIError) console.error(`Draft model error ${error.status}: ${error.message}`)
    else console.error('Draft model error', error)
  }
  return { drafts: heuristicDraft(body.note), usedModel: false }
})

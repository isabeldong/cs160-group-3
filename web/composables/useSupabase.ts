import { createClient, type SupabaseClient } from '@supabase/supabase-js'

let client: SupabaseClient | null = null

/** One browser-side Supabase client; the session persists in localStorage. */
export function useSupabase(): SupabaseClient {
  if (!client) {
    const { supabaseUrl, supabaseKey } = useRuntimeConfig().public
    client = createClient(supabaseUrl, supabaseKey, {
      auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true },
    })
  }
  return client
}

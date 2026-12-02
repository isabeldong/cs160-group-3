# Meals on Wheels Helper — website

The web version of the iOS app in [`../ios`](../ios). It is built with Nuxt 3, TypeScript and Tailwind CSS, and it uses the same Supabase backend ([`../supabase`](../supabase)), tables, access rules and demo accounts as the iOS app. It also writes data in the same formats, so the iOS app and the website can be used side by side, live.

## Run it

```bash
npm install
npm run dev          # http://localhost:3000
npm run typecheck
npm run build
```

Sign in with the demo accounts (`jordan@demo.org` volunteer, `dana@demo.org` coordinator, password `mealsdemo`). They come from `supabase/migrations/*_demo_accounts.sql`, so that migration must be applied to the project first.

## Deploy to Vercel

1. Import the repository in Vercel.
2. Set **Root Directory** to `web`. Vercel detects Nuxt and fills in the build settings.
3. Optional: add `OPENROUTER_API_KEY` under **Environment Variables** to turn on AI drafting.
4. In Supabase, go to **Authentication → URL Configuration**. Set the **Site URL** to the Vercel domain and add it to **Redirect URLs**, so sign-up confirmation links come back to the site.

The site is a client-rendered app (`ssr: false`). Data comes straight from Supabase under row-level security. The only server code is `server/api/draft.post.ts`, which Vercel runs as a function.

## Platforms

- **Phones:** a bottom tab bar, large tap targets, an action bar pinned above the tabs on each stop, and safe-area insets for notched screens. You can add the site to the home screen on iOS and Android (`public/manifest.webmanifest`), where it opens full screen.
- **Tablets and desktops:** a sidebar instead of tabs, and wider grids on the coordinator screens. Sheets open as centered dialogs instead of sliding up from the bottom.
- **Light and dark mode** follow the system.
- **Calls and directions:** phone numbers open as `tel:` links. Directions open Apple Maps on Apple devices and Google Maps everywhere else.
- **Voice notes** use the browser's Web Speech API (Chrome, Edge, Safari). In other browsers, the coordinator types the note instead.

## How it maps to the iOS code

| iOS | Web |
| --- | --- |
| `Models/Models.swift` | `utils/models.ts`, `utils/labels.ts` |
| `Models/SampleData.swift` | `utils/sampleData.ts` |
| `Services/SupabaseService.swift` (`Rows`) | `utils/rows.ts`, `composables/useSupabase.ts` |
| `Store/AppStore.swift` | `composables/useStore.ts` |
| `Services/SpeechTranscriber.swift` | `composables/useSpeech.ts` |
| `Services/InstructionDrafter.swift` | `server/api/draft.post.ts` (Claude) + `utils/drafter.ts` (rules) |
| `Views/Volunteer/*` | `pages/today.vue`, `pages/stop/…`, `pages/shifts.vue`, `components/volunteer/*` |
| `Views/Coordinator/*` | `pages/overview.vue`, `coverage.vue`, `recipients/…`, `follow-ups/…`, `components/coordinator/*` |
| `Views/Shared/*` | `components/ui/*`, `components/instructions/*`, `pages/profile.vue` |

The AI drafting route accepts only signed-in coordinators: it checks the caller's Supabase token with `is_coordinator()` before using the API key. It calls `claude-opus-5-5` with structured output and server-side refusal fallbacks. If there is no key, or the call fails, it returns rules-based drafts instead.

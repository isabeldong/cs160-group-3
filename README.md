# Meals on Wheels Helper

An app for East Bay Meals on Wheels volunteers and coordinators (CS160 Group 3, "Go Bears"). It runs on iOS (SwiftUI) and in any browser (Nuxt). Both clients share one Supabase backend, so a change made on the web shows up live on the phone, and the other way round.

| Folder | What it is |
| --- | --- |
| `ios/` | SwiftUI app. Open `ios/MealsHelper.xcodeproj` in Xcode 26+ and run on an iOS 26 simulator or device. Xcode fetches the `supabase-swift` package on first open. |
| `web/` | Nuxt 3 + TypeScript + Tailwind website for phones, tablets and desktops, installable to the home screen, deployable to Vercel. See [`web/README.md`](web/README.md). |
| `supabase/` | Database schema, row-level security and demo accounts, shared by both apps. |
| `video/` | Remotion project for the demo video. |

## Website quick start

```bash
cd web
npm install
npm run dev        # http://localhost:3000
```

To deploy on Vercel, import the repo and set **Root Directory** to `web`. Vercel detects Nuxt and needs nothing else. Details are in [`web/README.md`](web/README.md).

## Backend (Supabase)

The app talks to the Supabase project `ieimbjeewtisktomsuws` (URL and publishable key in `ios/MealsHelper/Services/SupabaseService.swift` and `web/nuxt.config.ts`). The schema is in `supabase/migrations/`:

- `…_schema.sql`: tables, row-level security, volunteer shift functions, realtime.
- `…_demo_accounts.sql`: two demo sign-ins, `jordan@demo.org` (volunteer) and `dana@demo.org` (coordinator). The password for both is `mealsdemo`.

The GitHub integration applies these migrations when they're pushed to `main`. You can also paste them, in order, into the dashboard's SQL editor. Then:

1. Sign in as the coordinator (welcome screen → **Coordinator**, in either app) and tap **Load demo data** on the Overview. This loads 3 routes, 12 fictional recipients, and two weeks of shifts dated from today. **Profile → Reset demo data** reloads them later.
2. Sign in as the volunteer on another simulator, phone, or browser. Changes sync live between them through Supabase Realtime.

**Access rules:**
- Coordinators can read and write everything.
- Volunteers see the schedule but only see recipients on routes they're assigned to.
- Volunteers change shifts only through the `check_in`, `request_swap`, `claim_shift`, and similar functions.
- Coordinators confirm pickups.

**Sign-up:** new accounts use email and password. Email confirmation is on by default, so new users must tap the link in their email before signing in. To skip that while testing, turn off **Authentication → Providers → Email → Confirm email**.

**Before using real data:**
- Delete the demo users.
- Change the rule that lets anyone sign up as a coordinator. It's in `handle_new_user` in the schema migration.

## How the design maps to our top 5 needs

| Need | Where it lives |
| --- | --- |
| 1. Entrance & drop-off before carrying the meal | Stop screen → **Before you get out** card at the top; reachable from the list or the route map |
| 2. Instructions current across shifts | One shared recipient record (`AppStore`). Every instruction shows who confirmed it and when; conflicting or undated notes are shown side by side until the coordinator keeps one |
| 3. What to do when a delivery can't be completed | **If no one answers** on every stop (program steps or a recipient-specific override), one-tap call coordinator, problem reporting with the next step, and a "Come back to" list |
| 4. Next step while carrying meals | Large type, action at the top, big bottom buttons (Problem / Delivered), keyboard dictation for notes |
| 5. Coverage when a volunteer can't take a route | Volunteers: availability, swap requests, open-shift pickup. Coordinator: Coverage tab, approve/decline pickups, assign by availability |

We kept the in-person check-in at pickup: the Today screen shows a check-in step, and the coordinator overview shows who has checked in.

**AI** (coordinator only): Recipient → **Record an update** transcribes speech, then drafts per-section instructions. On iOS both steps run on the device (`SFSpeechRecognizer`, Apple's Foundation Models). On the web, the browser transcribes (Web Speech API) and a server route drafts with Claude when `ANTHROPIC_API_KEY` is set. Both fall back to the same simple rules when no model is available. Drafts are labeled and are never published until the coordinator taps **Confirm & publish**.

## Structure

```
ios/MealsHelper/
  App/            App entry + role-based root
  Models/         Domain models, demo seed data
  Store/          AppStore: the shared record, synced with Supabase (optimistic writes + realtime)
  Services/       Supabase client & row mapping, speech transcription, instruction drafter
  Views/
    Auth/         Welcome, sign-in, sign-up onboarding
    Volunteer/    Today, route map, stop detail, outcome reporting, shifts & swaps
    Coordinator/  Overview, coverage, recipients & record editing, follow-ups
    Shared/       Theme, components, profile
```

The web app mirrors this layout in `web/` (`utils/models.ts`, `composables/useStore.ts`, `pages/`, `components/`).

iOS debug builds accept `-demoEmail <email>` (signs in with the demo password) and `-demoStop <n>` launch arguments for screenshots.

# Meals on Wheels Helper

SwiftUI iOS app for East Bay Meals on Wheels volunteers and coordinators (CS160 Group 3, "Go Bears").

Open `MealsHelper.xcodeproj` in Xcode 26+ and run on an iOS 26 simulator or device. On the welcome screen, tap **Volunteer** or **Coordinator** under "Explore the demo", or sign in with `jordan@demo.org` / `dana@demo.org`. All recipients, people, and phone numbers are fictional.

## How the design maps to our top 5 needs

| Need | Where it lives |
| --- | --- |
| 1. Entrance & drop-off before carrying the meal | Stop screen → **Before you get out** card at the top; reachable from the list or the route map |
| 2. Instructions current across shifts | One shared recipient record (`AppStore`). Every instruction shows who confirmed it and when; conflicting or undated notes are shown side by side until the coordinator keeps one |
| 3. What to do when a delivery can't be completed | **If no one answers** on every stop (program steps or a recipient-specific override), one-tap call coordinator, problem reporting with the next step, and a "Come back to" list |
| 4. Next step while carrying meals | Large type, action at the top, big bottom buttons (Problem / Delivered), keyboard dictation for notes |
| 5. Coverage when a volunteer can't take a route | Volunteers: availability, swap requests, open-shift pickup. Coordinator: Coverage tab, approve/decline pickups, assign by availability |

We kept the in-person check-in at pickup: the Today screen shows a check-in step, and the coordinator overview shows who has checked in.

**AI** (coordinator only): Recipient → **Record an update** transcribes speech on-device (`SFSpeechRecognizer`). It drafts per-section instructions with Apple's on-device Foundation Models, falling back to simple rules when Apple Intelligence isn't available. Drafts are labeled and are never published until the coordinator taps **Confirm & publish**.

## Structure

```
MealsHelper/
  App/            App entry + role-based root
  Models/         Domain models, demo seed data
  Store/          AppStore: the shared record, persisted to JSON in Application Support
  Services/       Speech transcription, instruction drafter
  Views/
    Auth/         Welcome, sign-in, sign-up onboarding
    Volunteer/    Today, route map, stop detail, outcome reporting, shifts & swaps
    Coordinator/  Overview, coverage, recipients & record editing, follow-ups
    Shared/       Theme, components, profile
```

Data is local to the device (no backend yet). **Profile → Reset demo data** restores the seed. Debug builds accept `-demoEmail <email>` and `-demoStop <n>` launch arguments for screenshots.

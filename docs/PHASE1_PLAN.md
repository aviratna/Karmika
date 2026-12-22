# Phase 1 plan and progress

Decisions agreed with the owner (answers to the first questions):
login / sign-up / profile screens designed in the same style; links to later-phase
screens hidden (feature switches in settings); phone text-to-speech for the speaker
button for now; help-line number is a placeholder setting; job alerts reach 10 km
(setting); normal digits for money, codes and phone numbers, Marathi digits for
times, dates and distances; one account can be worker and farmer; optional
e-Shram UAN on the worker profile with an "not Aadhaar" warning; Hindi and new
Marathi text to be checked by a native speaker.

| # | Step | Status |
|---|------|--------|
| 1 | Project setup: Flutter app, colours, Mukta font, translation files, shared parts | done |
| 2 | Web preview of screens 1–5 with sample data | done |
| 3 | Rest of Phase 1 screens (6, 9, 10, 18–23) + login, sign-up, profile (e-Shram UAN) | done |
| 4 | Database (Supabase): tables, settings table, no Aadhaar fields | done |
| 5 | Server rules (start code, 200 m, fake GPS, strikes, auto-accept, rating reveal) | done |
| 6 | Connect screens to real data | done (needs the owner's Supabase steps in `docs/DATABASE.md` to run for real) |
| 7 | Offline check-in with later sync | done: check-in, start, attendance and finish work without internet |
| 8 | Push notifications, SMS fallback, SMS receipts | |
| 9 | Admin website | stats page done (`docs/ADMIN.md`); complaints, disputes, users and settings screens to come |
| 10 | Privacy: consent screens, delete account | |
| 11 | Android test build and field-test checklist | |

## Notes
- Screen 2 "I need workers" goes straight to screen 5 in Phase 1 (screen 14 comes with permanent jobs in Phase 3).
- Screen 3: tap every work type you want alerts for, then the green button saves the choice.
- Screen 5 shows the first 3 work types (setting `post_need_work_types`).
- Android app ID is `com.kaammitra.app`. It cannot change after the app is on the Play Store; tell us before launch if you want a different one.
- Every push builds the Android test app on GitHub (Actions tab → "App build" → Artifacts). About 9 MB per APK.

## Step 3 notes

- All Phase 1 screens now exist with sample data: 6, 9, 10, 18–23, plus login (phone + code), sign-up, profile and the e-Shram UAN screen.
- The start code is made from a secret for each job and the current 10-minute window (numbers from settings). Farmer and worker phones make the same code without internet; the server will check it again later.
- The e-Shram UAN screen warns, but does not block, if the number looks like an Aadhaar number. Nothing Aadhaar-related is ever stored.
- Still sample-only until the backend steps: login accepts any code, voice recording is a button only, villages are placeholders, GPS distance is fixed at 60 m.
- Screenshots: `docs/preview/`.

## Step 4 notes

- Database design, access rules and starting values are in `supabase/`; plain explanation and the owner's Supabase steps in `docs/DATABASE.md`.
- 53 automatic checks (privacy, settings, who can see what) run on every change.
- Sending the database to the real Supabase project is a button the owner (or we, with permission) presses; nothing is sent automatically.

## Step 5 notes

- All rules run on the server as database functions; the app only asks. Explained in `docs/DATABASE.md`.
- The server makes exactly the same start code as the app (same fixed example checked on both).
- New settings: `start_code_max_new` (3, was hard-coded in the app), `checkin_early_minutes` (120), `offline_sync_max_hours` (24), `farmer_late_cancel_strikes` (0), `reconfirm_hours` (2), `checkin_max_accuracy_m` (100).
- Choices made where the guide was not exact (owner to confirm):
  1. "30 days of showing up clears 1 strike" = 30 days with no new strike, even if there was no work.
  2. When a block ends, the strikes that caused it are cleared (fresh start).
  3. Farmers get no strike for late cancels (setting `farmer_late_cancel_strikes` = 0; can be raised).
  4. A worker may leave free after the farmer lowers the rate; no answer within 2 hours = released.
  5. The receipt pays the full agreed daily rate, whatever the hours.
  6. A worker the farmer marks absent also gets the no-show strike.

## Step 6 notes

- The app has two modes. Built with the Supabase address and publishable key it uses the real database; without them it uses sample data (web preview, tests, the "test app" download).
- Every change goes through a server function, so all rules and settings apply. Screen reads use new read functions (`supabase/migrations/20261221000500_app_reads.sql`): the farmer's current job, the workers on it, the worker's current job, the farm pin.
- The farm pin: made from GPS (or the village) when the farmer first posts work, and moved to where the farmer stands when they press **Start work**, if the GPS is accurate enough (`checkin_max_accuracy_m`).
- Check-in: the phone checks the code first (no waiting on a typo); the server then checks code, distance, fake GPS, GPS accuracy and time again, and keeps every try.
- Location is read only at posting, Start work and check-in, never in the background.
- Phone numbers: a worker sees the farmer's number only after accepting; the farmer sees numbers only of accepted workers.
- Every screen has an empty state ("no work yet") and plain-language messages for refusals (blocked, job full, too early, too far, no internet...) in all three languages.
- Sign-up saves the person's "yes" to the privacy text (with its version) in the `consents` table.
- After **Work finished** the farmer rates each worker who came, one after another; the worker answers the receipt, then rates the farmer.
- Not yet: saving check-ins made without internet (step 7), SMS codes via MSG91 (step 8), the real village list.

## Website (added after step 6)

- `https://aviratna.github.io/Karmika/`: info page in Marathi, Hindi and English (who it is for, how it works, features, help for people without a smartphone, privacy), with the Android download and a link to the web app.
- `https://aviratna.github.io/Karmika/app/`: the app in the browser, on the real database. Work alerts while closed need the Android app.
- Published from main by the **Website** workflow; the Android download is refreshed by **App build** on main.

## Added on request (December 2026)

- 29 kinds of work in 5 groups (farm, driving, building and labour, home and shop, other),
  with "Other work" where the farmer types or says the work and a few details.
- Village search with a forgiving match (ण/न, ळ/ल, ी/ि mix-ups and close spellings) and
  "my village is not in the list".
- Speak-to-type on text boxes with Sarvam AI through our server (daily limit is a setting);
  the phone's own recognition is used only until Sarvam is set up.
- Admin stats page.

## Step 7: working without internet

- The phone keeps a copy of today's work, the start-code secret, the workers list,
  settings and work types, and the person's name and village (not the e-Shram number).
- With no signal, the worker's check-in and the farmer's Start, attendance marks, Confirm
  and Finish are kept on the phone with the time they were pressed, shown as done, and sent
  by themselves (every 30 seconds and when the app is opened) in the order they were made.
- The server checks each one for the time the phone recorded: the start code of that
  time, and at most `offline_sync_max_hours` old (setting). A check-in made before the
  farmer's finish still counts even if it reaches the server after it.
- If the server refuses a kept check-in once it arrives (for example too far), the check-in
  screen says why and the worker can try again.
- Logging out or deleting the account removes everything kept on the phone.

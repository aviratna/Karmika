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
| 8 | Push notifications, SMS fallback, SMS receipts | phone alerts done (`docs/ALERTS.md`); SMS waits for DLT registration |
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

## Review fixes (December 2026)

Twelve fixes from a review, one commit each. All text is in mr, hi and en.

| # | What changed |
|---|---|
| 1 | Work types load in the admin's order (`.order('sort', ascending: true)`); the only other `.order()` (complaints, newest first) was already explicit. The post screen starts on the farmer's last used work type (kept on the phone), else the first farm work; never "Other". |
| 2 | Home shows a "Your next work" card. Worker: work, time, place, Check in, a phone button to call the farmer, and "Confirm pay" after the farmer finishes. Farmer: work, time, "X of Y coming", and Who is coming. It reloads when home opens and whenever a screen opened from home closes. |
| 3 | "I need work" opens every job near the worker, one card at a time ("Work 2 of 5", Next; "No" moves on). Each card shows places left. Choosing work types is a first-time step ("Show all work" skips it) and stays in the profile. On the server, `jobs_near_me` leaves out jobs already accepted, and shows a job again after an early cancel. |
| 4 | Every location reading gives up after 10 seconds, the permission question included. Post shows "Sending…" and uses the village if there is no reading. Check-in shows "Finding your location…" with Try again. |
| 5 | Job times are India time (+05:30) whatever the phone's time zone: shown, posted, and used for "today/tomorrow". The CI also runs the time checks with the phone set to New York. |
| 6 | The post screen has a start-time row (setting `post_start_times`, default 7, 8, 9 AM and 2 PM). Times already passed today are greyed out. A server refusal says "That time has passed. Choose a later time or another day." |
| 7 | Log-out (and delete account) clears everything about the person kept on the phone, even without signal. Only the language stays. |
| 8 | Village names are kept on the phone after they are looked up, so they show offline too. The app shows nothing, never an id, until a name is known. |
| 9 | Help: the big Speak button really records (speak-to-type) into a new short text box. The words, and optionally a link to the current job, go with the complaint (new column `complaints.message`). |
| 10 | No text says someone "has been told" or that an SMS was sent. It now says, for example, "Saved. The farmer will see it in the app." A check reads all three translation files. |
| 11 | "New" instead of 0.0 for someone with no ratings. Short messages show at the top, not over the bottom buttons. Log-out asks first and has a log-out icon. For TalkBack, number keys are read once, disabled buttons are read as disabled, and chosen tiles are read as "selected". |
| 12 | Book vehicle and I'm a driver stay hidden while `feature_vehicles` is off. The home Speak button is now "Complaint" and opens Help. |

New database changes, not yet applied to the real project: `20261223000100_job_list`, `20261223000200_default_data_3` and `20261223000300_complaint_message`. They are applied when this work reaches `main` (Supabase GitHub link).

### Choices where the instructions were not exact

- **Item 2, one card only:** when a person has both a job as a worker and one as a farmer, the card shows the one that starts sooner, so home still fits a small phone. The call button is a square phone icon next to Check in: two labelled buttons side by side squeezed the Marathi on a 400-wide phone, and stacking them pushed "I need work" off small screens.
- **Item 3, early cancel:** "early" means a cancel that got no strike (made at least `free_cancel_hours` before the start). After a late cancel, or after "No", the job stays hidden. The Next button wraps from the last job back to the first.
- **Item 3, first-time step:** it shows only until the worker saves work types or presses "Show all work". Log-out resets it (item 7).
- **Item 4, check-in timeout:** after a timeout, the check-in screen shows "Location is off or not allowed" with Try again, not the code entry. The server needs a location to accept a check-in, so a code typed without one would only be refused.
- **Item 5:** a fixed +05:30 offset, not the timezone package, because India has no summer time. Times the phone records for offline actions are real moments, so they are unchanged.
- **Item 6:** the start-time list is the setting `post_start_times`. It is added by a new default-data migration (older ones are already deployed and frozen). Today is switched off once all of today's times have passed.
- **Item 7:** log-out also clears voice consent and the "work types asked" flag, so the next person is asked again.
- **Item 9:** only the words are stored, not the recording, to keep private voice data off the server. The job link is ticked by default when the person has a current job, and can be unticked. The complaint text is not shown on the stats page (numbers only). It will be shown in the admin complaints screen (step 9).
- **Item 10:** "we will call you within N hours" on Help stays, because it is the support team's own promise, not an app message. Login codes really are sent by SMS.
- **Item 11:** short messages show near the top of the screen. Flutter has no built-in top position, so a large bottom margin is used.
- **Item 12:** the Speak button is renamed "Complaint" (with the microphone icon) because Help is where speaking now records something. When `feature_vehicles` is switched on, the vehicle buttons say "coming soon" until their screens exist.

## Home tabs, contractors and admin numbers (December 2026)

- **Home tabs:** Worker (कामगार), Employer (मालक) and Contractor (मुकादम) at the top of home.
  Each tab shows only its own big button and work list. The phone remembers the last tab;
  log-out resets it to Worker.
- **Contractors bring a group** (new; not in the build guide):
  - When accepting a job, a contractor says how many people they will bring (from 1 up to
    the places left). They take that many places in one go.
  - The farmer sees one name with "Group of 8".
  - At check-in, the contractor types the start code and says how many came.
  - The receipt is for all of them (rate × people).
  - Every "how many are coming" count, the stats page included, adds up group sizes.
  - Database change: `20261223000400_contractors_and_admin_phones` (new columns
    `job_responses.group_size`, `attendance.people`, `receipts.people`).
- **Admin numbers:** the new list `admin_phones` makes anyone who logs in with a listed
  number an admin. The owner adds numbers in Supabase's SQL Editor (`docs/ADMIN.md`), so no
  phone number is in this public repository.
- **Home scrolls** on small phones: the big button is about a third of the screen, so the
  tabs, the next-work card and help still fit.

Choices made:
- A group is one entry. Cancelling frees all its places, and a farmer marking the
  contractor present counts the whole group.
- Ratings, no-shows and strikes apply to the contractor, not to each person in the group.
- The group's names are not collected. The contractor answers for the group.
- On the worker's own screens (today card, "My work"), a contractor's job looks the same as
  a worker's, apart from the check-in question. The farmer's screens show the group size.

## Step 8: phone alerts (push notifications)

- Database events put alerts in an outbox (`notifications`): new work nearby, pay raised, someone
  coming, new bid, bid accepted or refused, cancelled, "still coming?", and vehicle bookings. The
  `send-push` function sends them with Firebase in each person's language.
- Settings: `push_quiet_from_hour` 21 and `push_quiet_to_hour` 6 (no job alerts at night; they wait
  until the morning, unless the work was filled), `push_new_job_max` 300, `push_function_url`.
- The app asks for permission after login, opens the right screen when an alert is tapped (only the
  app's own screens), shows an alert that arrives while the app is open at the top with "Open", and
  forgets the phone at log-out (shared phones).
- Choices: a worker with no work types chosen gets every job nearby; the farmer is not told about
  their own actions (e.g. accepting a bid); alerts that fail are tried again up to 5 times; the web
  version has no alerts (the Android app does).
- Owner's steps: `docs/ALERTS.md` (Firebase project, four GitHub variables, one Supabase secret,
  Functions deploy, one SQL line).

## Second review fixes (December 2026)

1. **Old jobs.** A job not started `job_stale_hours` (new setting, 6)
   after its start time no longer shows as current work on home, for the
   worker or the farmer; upcoming jobs come first. In My work / Work I
   gave it shows as "Missed / over". A job running every 15 minutes
   marks such open jobs `expired`. Who is coming says "Nearby workers
   see your work" only while the job is open and still ahead.
2. **Refresh.** My work, Who is coming and Check in reload when you come
   back from Cancel, Check in or Start work. A job the worker cancelled
   stays in My work for a day as "Cancelled by you".
3. **Drop-outs.** Who is coming lists workers who cancelled (name, when,
   reason) under "Dropped out"; the seat count already went down. The
   worker's message now says where the farmer sees it.
4. **See new work near you** opens the job list.
5. **Empty job list** is titled "No new work". If there is open work of
   other types nearby: "Showing only your work types" and a "See all
   work" button.
6. **Village.** If the saved village is switched off or removed, the app
   opens on "Name and village" and asks for it again. Profile has
   "Change name or village".
7. **Change price / time** has the start-time row and the Rs 50 price
   step. Changing the time asks workers already coming "Still coming?"
   (they can cancel without a strike until they answer).
8. **Post once.** After Send the app goes to Who is coming for the new
   job.
9. **Start work** says "too early" at once, before waiting for GPS.
10. **Small fixes:** "1 worker / 1 place / 1 person"; one colour per
    status; top messages below the header with a ✕; logout resets the
    home tab (it already did); bigger start-time text; one microphone on
    Help and a ✓ on the job link; selected tiles and tabs (already) and
    the header read as one heading; "Fewer" read as a disabled button;
    the whole home card can be tapped.
11. **Web addresses** follow each screen, so Back and refresh keep the
    place (after language, login and sign-up).

### Choices where the instructions were not exact

- 1: only *open* jobs are marked `expired` in the database. A *filled*
  job that never started is shown as "Missed / over" in the lists but
  keeps its status, so its workers' records stay as they were. A missed
  job can still be opened from the lists.
- 2: "for a day" is counted from the cancel time.
- 3: drop-out reasons use the same words as the worker's cancel screen.
- 5: the app asks the server a second time (all types) only when the
  first list is empty.
- 6: a village the server can no longer read counts as gone. "Change
  name or village" reuses the sign-up form without asking consent again.
- 7: the new time stays on the same day. Workers are told in the app
  and by the existing "still coming?" alert, not by SMS.
  `change_rate_step` (Rs 25) is no longer used by the app. Workers' own
  bids keep their Rs 25 step (`bid_step`).
- 8: we went to Who is coming instead of clearing the form. Back then
  goes home.
- 10: Marathi and Hindi words for worker/place don't change for one,
  so only the English lines needed plurals. The message ✕ closes it
  (one tap). `feature_vehicles` is on, as switched on with Phase 2.
- 11: the addresses keep the `#/` form, because GitHub Pages can't
  refresh plain paths.

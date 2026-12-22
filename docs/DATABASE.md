# Kaam Mitra database (Supabase)

The database is where the app keeps people, jobs, attendance, receipts,
ratings and complaints. It runs on **Supabase** (PostgreSQL with the PostGIS
map add-on), in Supabase's Mumbai data centre.

## What is in it

| Table | What it holds |
|---|---|
| `settings` | Every rule number from section 5 of the guide (200 m, 3 strikes, 6 hours, …). Changed in the admin website, never in the app code. Every change is recorded in `settings_history`, and impossible values (for example a 5 m radius) are refused. |
| `work_types`, `villages` | The work list (cotton picking, spraying, …) and the villages. |
| `profiles` | One row per phone number: name, language, village, the optional **e-Shram UAN**, and counters the server keeps (strikes, rating, jobs done). |
| `worker_work_types` | Which work each worker wants alerts for (screen 3). |
| `places`, `jobs`, `job_responses` | Farm pins, posted work, and who accepted. |
| `attendance`, `checkin_attempts` | Check-ins (time, place, method, fake-GPS flag) and every try, for disputes. |
| `receipts`, `cancellations`, `strikes` | End-of-work receipts, cancels and strikes. |
| `ratings`, `complaints` | Ratings (hidden until revealed) and complaints. |
| `consents`, `verifications`, `admins` | Privacy agreements, identity-check results (later phases) and the support team list. |

Vehicles and rides (Phase 2) and permanent jobs (Phase 3) will be added in those phases.

## Privacy, built in

- **No Aadhaar.** There is no column for an Aadhaar number or an Aadhaar card picture. An automatic check fails if anyone ever adds one.
- **Phone numbers stay private.** Other people see only a "public card" (name, village, rating). The phone number is given only to the farmer and the workers of the same accepted job, so the call button works.
- **Locked by default.** Every table starts closed. Each permission is opened on purpose: you see your own data, plus what you need for a job you share with someone.
- **The start code secret** is readable only by the farmer and the accepted workers, so both phones can make the same code with no internet.
- **Ratings** are hidden from the person rated until both sides have rated, or after 48 hours (a setting).
- **Nobody can give themselves extra rights.** Making someone an admin, clearing strikes or changing settings is not possible from the app.

## Server rules (step 5)

The app never changes jobs, attendance, strikes or receipts directly. It asks
the server, and the server checks the rules using the numbers in `settings`:

| What the app asks | Rules the server checks |
|---|---|
| Post work (screen 5) | 1–50 workers, rate at least ₹100, start time in the future, your own farm, not blocked |
| Accept / decline (screen 4) | Job still open and not full, not your own job, not blocked. Accepting gives the phone the start-code secret for offline check-in |
| Job alerts (screen 4) | Open work within 10 km of your village, only the work types you chose |
| Cancel (screen 9) | Less than 6 hours before start = 1 strike. 3 strikes = blocked 3 days |
| Change the rate | If the rate goes down, accepted workers are asked again and may leave without a strike |
| Start work (screen 20) | Only the farmer; from 2 hours before the start time |
| Check-in (screen 21) | Right code for that 10-minute window, within 200 m, no fake GPS, GPS accurate enough, from 2 hours before until 1 hour after start, at most 5 wrong codes. Every try is kept for disputes. Offline check-ins may arrive up to 24 hours later |
| Attendance (screen 22) | Farmer ticks only workers without a smartphone; cannot untick someone who used the code |
| Finish (screen 23) | One receipt per worker who came: start, end, hours, amount. "Wrong" opens a pay complaint |
| Rating (screen 18) | Only people you worked with; shown when both have rated |

Automatic jobs run every 5 minutes on Supabase:
- no check-in 1 hour after the start = no-show and 1 strike
- receipts with no answer for 3 hours = accepted
- ratings shown after 48 hours
- blocks lifted when they end
- 30 days without a new strike clears one strike
- workers who don't re-confirm a lowered rate in time are released (no strike)

Error codes the app turns into friendly messages: `KM001` not signed in,
`KM002` blocked, `KM003` value outside the limits, `KM004` job not open / full /
already done, `KM009` not your job, `KM010` wrong time.

## Checks

`scripts/db_test.sh` builds a fresh database and runs 127 checks: privacy, settings, who can see what, and every rule above. GitHub runs them on every change ("Database checks" in the Actions tab), on plain PostgreSQL and on Supabase's own database software.

## What the owner needs to do (about 10 minutes)

1. Go to **supabase.com** and sign in.
2. Press **New project**.
   - Organisation: your own (Free plan is fine for testing).
   - Name: `kaam-mitra`.
   - **Database password:** press **Generate a password** and save it in a safe place (password manager). Do not send it to anyone, including in chat.
   - **Region: South Asia (Mumbai)**. This keeps data in India and makes the app faster here.
   - Press **Create new project** and wait about 2 minutes.
3. In the project, press **Connect** (top of the page). Choose **Session pooler** and copy the long line that starts with `postgresql://`. Replace `[YOUR-PASSWORD]` in it with the password from step 2.
4. On **github.com**, open the Karmika repository → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**.
   - Name: `SUPABASE_DB_URL`
   - Secret: the line from step 3
   - Press **Add secret**. GitHub keeps it hidden; nobody can read it back, not even you.

### Connecting the app (step 6)

The app now talks to the database. To try the real app on a phone:

5. **Send the database to Supabase.** On github.com → **Actions** →
   **Database deploy** → **Run workflow**. Keep **"Also add the 4 placeholder villages"** ticked
   for now (the real village list comes later). This button only appears for
   work on the main branch.
6. **Turn on phone login.** In Supabase: **Authentication → Sign In / Providers
   → Phone** → switch it on → **Save**.
   - Until MSG91 is ready (step 8) no real SMS can be sent, so add **test
     numbers**: in the same Phone box, under **Test phone numbers and OTPs**,
     add lines like `919800000001=123456` (91 + the 10-digit number, then a
     6-digit code). Logging in with that number then accepts that code, and
     Supabase sends no SMS.
   - If Supabase asks for an SMS provider before it lets you save, pick any
     (e.g. Twilio) and type `test` in its boxes; test numbers never use it.
7. **Give the app the project's address and public key.** In Supabase:
   **Project Settings → API Keys** → copy the **Publishable key** (starts with
   `sb_publishable_`). This key is meant to be inside apps; it is not secret.
   Then on github.com → Karmika → **Settings → Secrets and variables →
   Actions → Variables tab → New repository variable**, twice:
   - `SUPABASE_URL` = `https://<your project id>.supabase.co`
   - `SUPABASE_PUBLISHABLE_KEY` = the key you copied
8. The next **App build** on GitHub then makes a second download,
   **kaam-mitra-android-real-app**, that uses your database. The first
   download (sample data) stays for trying the screens without an account.

Never put the **secret** key (starts with `sb_secret_`) or the database
password in the app or in a variable.

## For developers

- Database changes live in `supabase/migrations/` and are applied in name order.
- `supabase/migrations/20261221000300_default_data.sql` is made by
  `python3 supabase/tools/make_default_data.py` from the app's demo files, so the
  app and the database start with the same values. GitHub checks they match.
- `supabase/seed.sql` adds the four placeholder villages for testing only.
- Once the database has been sent to Supabase, never edit a migration that was
  already sent: add a new file. (New settings then need their own small
  migration as well as a line in the demo `settings.json`.)
- Supabase gives new tables and functions to every role automatically. Each new
  migration must take that back (see "Final lock" in the access-rules migration);
  the checks in `01_schema.test.sql` fail if it is forgotten.

## Villages

`20261222000500_vidarbha_villages.sql` loads about 16,370 places of the 11 Vidarbha districts:
every village from the government's Local Government Directory (lgdirectory.gov.in), with
Marathi and English names, taluka and district, plus each taluka's main town ("… (town)").
About 93% of villages have a location, taken from the middle of the village's shape in
DataMeet's "Indian Village Boundaries" (© DataMeet contributors, Open Database License).
Towns are placed at the middle of their taluka until a better location is known. The file is
made by `supabase/tools/make_villages.py`; the four placeholder villages are switched off.
Villages people type because they are missing are listed on the admin stats page.

## Two ways the database gets updated

Your Supabase project is linked to this GitHub repository (Supabase → Project Settings →
Integrations → GitHub). Because of that link, Supabase applies new database changes **by
itself** a minute or two after main changes; you can see it as the "Supabase" check next to
the latest commit on GitHub. The **Database deploy** button still works as a backup, but
press it only after that check is green. If both run at the same moment they collide, and
the button shows an error like `duplicate key value violates unique constraint
"schema_migrations_pkey"` (no harm is done; press it again later and it says it is up to date).

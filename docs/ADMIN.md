# Admin stats page and Sarvam speech: setup

## 1. The admin stats page

Address: `https://aviratna.github.io/Karmika/admin/` (published with the website from main).

It shows, for the last 7, 30 or 90 days compared with the period before:

- **Number tiles:** jobs posted, workers asked for and found, places filled %, wages paid,
  new workers and farmers, no-shows, late cancels, complaints, receipt disputes.
- **Needs attention:** talukas where too few workers were found, many workers did not come,
  or complaints piled up.
- **Where business is growing:** talukas with many more jobs than before, and the busiest ones.
- **Last 12 weeks:** workers asked for compared with workers found.
- **By area:** every district and taluka (click a heading to sort).
- **Kinds of work, complaints**, the "Other work" titles farmers typed (ideas for new work
  types) and villages people typed that are not in the list yet.

It shows counts only, never names or phone numbers. The limits for "needs attention" and
"growing" are settings (`admin_attention_*`, `admin_growth_pct`).

### Making someone an admin (once per number)

The repository is public, so admin numbers are **never written in git**. They are kept in
a list inside the database (`admin_phones`) that the app cannot read or change. Whoever
logs in with a number on that list is an admin. This list exists once the "contractors and
admin numbers" change is on main.

1. **Allow the number to log in.** Real SMS is not set up yet (step 8), so add it as a
   test number: Supabase → **Authentication** → **Sign In / Providers** → **Phone** →
   *Test Phone Numbers and OTPs*. Add a line `91XXXXXXXXXX=CODE` with the number and a
   6-digit code **only that person knows** (not 123456). Save.
2. **Put the number on the admin list.** Supabase → **SQL Editor** → **New query**, paste
   this with the 10-digit number (no +91, no spaces), and press **Run**:

   ```sql
   insert into public.admin_phones (phone) values ('XXXXXXXXXX');
   ```

   It does not matter whether the person has logged in before.
3. **Log in** on the admin page with that number and code. The numbers appear.

To remove someone: `delete from public.admin_phones where phone = 'XXXXXXXXXX';`

## 2. Speak-to-type with Sarvam AI

The app records a few seconds of speech, our server function `speech-to-text` sends it to
Sarvam AI (model `saaras:v4`) with the kinds of work as hints, and the words come back into
the box. Recordings are not stored or logged. Each person can use it `speech_max_per_day`
times a day (setting; Sarvam charges per use). The first time, the app asks permission and
explains this in the person's language.

Until the steps below are done, the microphone uses the phone's own speech recognition.

1. **Sarvam account and key.** Sign up at sarvam.ai, open the dashboard and create an
   **API key**. Do not paste it in chat or in GitHub.
2. **Save the key in Supabase.** Supabase → **Edge Functions** → **Secrets** (sometimes under
   *Manage secrets*) → add name `SARVAM_API_KEY`, value: your Sarvam key → **Save**.
3. **A Supabase access token for GitHub** (lets GitHub send the function). Supabase → your
   account picture (top right) → **Account preferences** → **Access Tokens** → **Generate new
   token**, name it `github-functions`. Copy it.
   *(Do not reuse the token that was pasted in chat earlier: revoke that one on the same page.)*
4. **Save it on GitHub.** Repository → **Settings** → **Secrets and variables** → **Actions** →
   **Secrets** tab → **New repository secret**: name `SUPABASE_ACCESS_TOKEN`, value: the token.
5. **Send the function.** GitHub → **Actions** → **Functions deploy** → **Run workflow**.
   A green tick means it is live.

To stop using Sarvam at any time, delete the `SARVAM_API_KEY` secret in Supabase, or set
`speech_max_per_day` to 0.

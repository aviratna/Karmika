# Phone alerts (push notifications)

Kaam Mitra tells people about things on their phone, even when the app is
closed. The alerts use Google's free **Firebase Cloud Messaging**.

| Who | Is told when |
|---|---|
| Worker | new work nearby for their work types (within `alert_radius_km`); pay raised; their rate was accepted or refused; the farmer changed the job ("still coming?"); the job was cancelled; a vehicle will pick them up |
| Farmer | someone is coming; a new rate was asked; someone cancelled; the driver accepted or said no |
| Driver | a new booking; a booking was cancelled |

- **Language:** alerts are in the person's language. The texts are in the app's translation files (keys starting with `push`).
- **Quiet hours:** job alerts are not sent at night (`push_quiet_from_hour` 21 to `push_quiet_to_hour` 6, India time). They go out in the morning, unless the work has been filled by then. Cancellations and vehicle alerts are always sent.
- **Limit:** one new job is told to at most `push_new_job_max` workers (300), nearest first.
- **Privacy:** an alert says only what the person can already see in the app. At log-out the phone is forgotten, so on a shared phone the next person never gets the last person's alerts.

## What you need to do (once, about 20 minutes)

### 1. Create the Firebase project
1. Go to **console.firebase.google.com** and sign in with a Google account.
2. **Create a project** → name `kaam-mitra` → you can switch Google Analytics **off** → Create.
3. On the project page, click the **Android** icon ("Add app"):
   - Android package name: `com.kaammitra.app` (exactly this)
   - App nickname: `Kaam Mitra`
   - Click **Register app**.
4. Click **Download google-services.json**. Open it with Notepad. Do **not** put this file in GitHub or in the chat. You need four values from it:

| In google-services.json | GitHub variable name |
|---|---|
| `"current_key"` | `FIREBASE_API_KEY` |
| `"mobilesdk_app_id"` | `FIREBASE_APP_ID` |
| `"project_number"` | `FIREBASE_SENDER_ID` |
| `"project_id"` | `FIREBASE_PROJECT_ID` |

   Click **Next** through the remaining Firebase steps. Ignore its instructions about Gradle: the app is already set up.

### 2. Put the four values in GitHub
GitHub → your repository → **Settings** → **Secrets and variables** → **Actions** → **Variables** tab → **New repository variable**. Add the four names above, each with its value (without the quotes).

These four are public values that go inside every app. That's normal for Firebase: they can't be used to send alerts.

### 3. Give Supabase the sending key
1. In Firebase: the gear icon → **Project settings** → **Service accounts** tab → **Generate new private key** → **Generate key**. A `.json` file downloads.
   **This file is secret.** Never put it in GitHub, the chat or an email.
2. In Supabase: **Edge Functions** → **Secrets** → **Add new secret**:
   - Name: `FIREBASE_SERVICE_ACCOUNT`
   - Value: open the .json file with Notepad, select everything (Ctrl+A), copy and paste it.
   - Save.
3. Keep the .json file somewhere safe, or delete it: you can always make a new one.

### 4. Send the function to Supabase
GitHub → **Actions** → **Functions deploy** → **Run workflow**. Wait for the green tick.

### 5. Tell the database where the function is
In Supabase → **SQL Editor**, run this one line. Put your own project address in it: the same address as the `SUPABASE_URL` variable, followed by `/functions/v1/send-push`.

```sql
update public.settings set value = to_jsonb('https://YOUR-PROJECT.supabase.co/functions/v1/send-push'::text) where key = 'push_function_url';
```

### 6. Install the new app
Once the app build after step 2 is green, install the app from the website again. When it asks **"Allow Kaam Mitra to send you notifications?"**, tap **Allow**.

## Try it (two phones)
1. Phone A logs in as a farmer, phone B as a worker in the same village, with the cotton work type on.
2. Close the app on phone B.
3. A posts cotton work for tomorrow. Within a minute, B gets **"नवीन काम: कापूस वेचणी"**. Tapping it opens the job.
4. B accepts. A gets **"… येत आहे"** ("… is coming").

## If alerts don't arrive
- **Phone settings → Apps → Kaam Mitra → Notifications** must be on. Some phones (Xiaomi, Vivo, Oppo) also need **Battery → No restrictions** for the app.
- Supabase → **Table Editor** → `notifications`:
  - No rows: the person's phone hasn't registered. Log out and in again, and allow notifications.
  - Rows with `error` = `firebase`: check the `FIREBASE_SERVICE_ACCOUNT` secret and run "Functions deploy" again.
  - Rows with no `sent_at`: check the `push_function_url` setting (step 5).
- Supabase → **Edge Functions** → `send-push` → **Logs**: shows any errors.

## SMS (later)
SMS alerts for people without internet will be added once your DLT registration is ready. They will use the same outbox.

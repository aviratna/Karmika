# Google Maps key (needed from Phase 2 step 3)

## What the key is for

| Part of the app | Needs the key? |
|---|---|
| Android app: the map screen (8) and live vehicle tracking (12) | **Yes** |
| Android app: everything else (jobs, bids, check-in, booking a vehicle, fares) | No |
| Driver's "Show the road (GPS)" button | No: it opens the phone's own Google Maps app |
| Web version | No: it shows a list sorted by distance instead of a map |
| Distances and fares | No: our database works them out from the farm pin and village |

Without the key, the Android app still works. Only the map areas are empty.

**Cost:** map views in the Android app are free with no limit (Google's "Maps SDK for
Android"). Google still asks for a card when you create the account. Do not switch on
other Maps services, so nothing can be charged.

## Steps (about 15 minutes)

1. **Google Cloud account.** Go to console.cloud.google.com and sign in with a Google account
   your team will keep (not a personal one that may leave).
2. **New project.** At the top, open the project menu → **New project** → name it `kaam-mitra`
   → **Create**. Make sure it is selected at the top.
3. **Billing.** Left menu → **Billing** → link a billing account (add the card). This is
   needed even though Android map views are free.
4. **Switch on the Android map only.** Left menu → **APIs & Services** → **Library** → search
   **Maps SDK for Android** → **Enable**. Switch on nothing else.
5. **Create the key.** **APIs & Services** → **Credentials** → **Create credentials** → **API key**.
   Copy the key (starts with `AIza`).
6. **Limit the key** (so nobody can misuse it): click the new key →
   - *API restrictions* → **Restrict key** → tick only **Maps SDK for Android** → **Save**.
   - *Application restrictions* → **Android apps**, package `com.kaammitra.app`. The test
     builds do not have a permanent signing key yet (Phase 1 step 11), so add the SHA-1
     fingerprint later, when that key exists. Until then, leave this on **None**.
7. **Save the key on GitHub, not in chat.** Repository → **Settings** → **Secrets and
   variables** → **Actions** → **New repository secret**: name `GOOGLE_MAPS_API_KEY`, value:
   the key. The app build puts it into the Android app. It never goes into this public
   repository.
8. **Optional: a spending alarm.** **Billing** → **Budgets & alerts** → a budget of ₹500 a month,
   with an email at 50%. If anything is ever charged, you hear about it.

Then tell Claude "the Maps key is saved". The next app build includes it.

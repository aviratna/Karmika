# Phase 2 field test (two phones)

You need **two Android phones** with the latest app from the website (uninstall
an older test app first if it says "App not installed"), and two numbers you can
log in with (test numbers from Supabase, or real ones once SMS is on).

- **Phone A**: the farmer (Employer tab). Later also the worker.
- **Phone B**: the driver (Driver tab).

Tick each line. If something goes wrong, note the time, the phone and what the
screen said, and send a photo of the screen.

## 1. Pay and bids
- [ ] A: post work (e.g. 4 workers, ₹400, tomorrow 8 AM).
- [ ] A: "Who is coming" → **Change price / time** → raise to ₹450 → Send changes.
- [ ] B (as Worker tab): **I need work** shows the job first, with the orange "Pay raised ₹400 → ₹450".
- [ ] A: Change price / time → Allow bids **Yes**, **3 hours** → Send.
- [ ] B: **Ask a different rate** → ₹500 → OK → "You asked ₹500 · waiting for the farmer".
- [ ] A: Bids tab → ✓. B now shows as coming at ₹500.

## 2. Map
- [ ] Either phone: home → **Map**. The map opens at your village (not a blank grey box).
- [ ] Work tab shows the job as an orange pin; tap it → View opens the job.
- [ ] Workers tab shows green pins with counts; 2 / 5 / 10 km changes the circle.

## 3. Driver sign-up
- [ ] B: home → **Driver** tab → **Driver screen** → choose Pickup, seats, number (e.g. MH 32 AB 1234), rate → Save.
- [ ] B: tap **Offline** so it turns green **Online**.
- [ ] A: Map → **Vehicles** tab shows 1 pickup online at B's village.

## 4. Book a vehicle
- [ ] A: "Who is coming" → **Book vehicle** → Pickup → check the village → B is listed with minutes and fare → **Book**.
- [ ] A: the card says "Waiting for … to accept".
- [ ] B: the purple **New booking** card shows the workers, village → farm, fare. Tap **Accept**.
- [ ] A: the card now shows B's name, vehicle number, pickup time, **Call driver** (try it) and **Track vehicle**.

## 5. Tracking and pickup (on the day, from 1 hour before pickup)
- [ ] B: keep the driver screen open and drive (or walk) a little. Allow location when asked.
- [ ] A: **Track vehicle** → the purple vehicle pin moves within about a minute; "In … min".
- [ ] A (log in as a worker who accepted the job) → home shows the purple pickup strip → tap → **I'm at pickup**.
- [ ] B: the pickup stop shows "1 waiting". Tick it, then tick **Farm**.
- [ ] B: Today's earnings and trips go up.
- [ ] A (farmer): attendance screen shows that worker with **Vehicle**.
- [ ] After the trip, A's Track vehicle no longer shows the vehicle.

## 6. Switching off (if something is badly wrong)
In Supabase → Table Editor → `settings`, set `feature_vehicles`, `feature_bidding` or
`feature_map` to `false`. The app hides that part the next time it opens.

# Phase 2 plan: bidding, map, vehicles and drivers

Screens 7, 8, 11, 12 and 13 of the build guide, plus the owner's choices of December 2026.
Each step ends with checks passing, a commit, and a short note to the owner.
Nothing reaches `main` (or the real database) without the owner's OK.

## Choices agreed with the owner

- **Raising the pay gives priority.** When a farmer raises the pay, nearby workers are
  alerted again. Until phone alerts exist (Phase 1 step 8), the job moves to the top of
  their "I need work" list with an orange tag, "Pay raised ₹400 → ₹450".
- **Bidding:** the farmer allows bids for one job, with a time limit (1 h, 3 h, 6 h or
  until next morning, from the setting `bid_limits`). A worker can accept at the posted
  rate or ask their own rate (− / + in ₹25 steps). The farmer sees each bid with ✓ / ✗.
  When the time ends, open bids close and the farmer is told.
- **Maps:** Google Maps on Android. On the web version, the map is replaced by a
  list sorted by distance, because Google charges per map view on the web.
- **Fares:** each driver sets their own rate per km, within limits in settings. Fare =
  distance × rate, with a minimum fare. Paid in cash to the driver; online payment is
  Phase 4.
- **Location privacy** (guide, section 5): a driver's position is shared only while
  they are online with a trip, and the worker's only at check-in. Never all day.

## Steps

| # | Step | What it needs from the owner |
|---|------|------|
| 1 ✅ | **Pay and bids (server):** change pay, allow bids with a time limit, worker bids, farmer accepts or rejects, bids close on time, "pay raised" priority in the job list. New settings: `bid_step`, `bid_min_pct`/`bid_max_pct` (how far a bid may be from the posted rate). | nothing |
| 2 ✅ | **Pay and bids (app):** screen 7 "Price and time limit" from the "Who is coming" screen; the "Bids" tab with ✓ / ✗ and the countdown on screen 6; "Ask a different rate" and the "Pay raised" tag for workers. Turns on the `feature_bidding` setting. | nothing |
| 3 ✅ | **Map (screen 8):** tabs for work, workers and vehicles; filters by type and distance (2 / 5 / 10 km); a pin opens a card with View / Call / Book. Only approximate places are shown: workers at their village, never their home. | a Google Maps API key (steps in `docs/MAPS.md`) |
| 4 ✅ | **Drivers (server + screen 13):** "I'm a driver" sign-up (vehicle type, seats, number, rate per km); online / offline switch; new booking card with Accept / No; trip stops to tick; today's earnings. | nothing |
| 5 ✅ | **Book a vehicle (screen 11):** choose auto (4), pickup (10) or trolley (15); pickup point → farm; nearby online drivers with fare and minutes away; book. The job's workers see the pickup time and place. | nothing |
| 6 ✅ | **Track the vehicle (screen 12):** the driver's live position during the trip, minutes away, driver card with call, and "I'm at pickup". The driver ticking a stop counts as attendance for those workers (screen 22, "Vehicle"). | nothing |
| 7 ✅ | **Home and wrap-up:** the Driver tab on home, "Book vehicle" for employers and contractors, turn on `feature_vehicles`, an Android test build, and a field-test list. | test on two phones |

Steps 1–2 make bidding usable on their own, so they can go to `main` first if the
owner wants. Steps 3–7 need the Google Maps key for the map parts. The server parts
of 4–6 can be built and tested without it.

## Open points (to settle while building)

- Who books a vehicle: the farmer for their job, or a contractor for their group? The plan
  allows both.
- What happens when a driver cancels a booked trip: the next driver is asked
  automatically, and the farmer is told. Driver strikes follow the same rules as workers.
- Commission or booking fees: none in Phase 2 (guide, open question).

## Progress

- **Step 1 done** (server): migrations `20261224000100_default_data_4` (new settings `bid_step`,
  `bid_min_pct` 70, `bid_max_pct` 200, `bid_next_morning_hour` 7, `pay_raised_top_hours` 24)
  and `20261224000200_bidding` (functions `set_job_bidding`, `place_bid`, `accept_bid`,
  `reject_bid`, `close_expired_bids` every 5 minutes; `jobs_near_me` puts raised pay first and
  shows the old rate, and the worker's own bid; `farmer_current_job` gives the bid time limit).
  Bids still need `feature_bidding` on, which happens with step 2.
  Choices: bids are for one person (not a contractor's group); a farmer can accept a bid only
  while bids are open; raising the pay never lowers an accepted bid; "next morning" is at
  least an hour away, and a time limit never goes past the work's start.
- **Step 2 done** (app): screen 7 "Price and time limit" (opened from "Who is coming" with
  "Change price / time", now always shown while the job is open); the bids tab, countdown,
  ✓ / ✗ on screen 6 now work for real; workers see "Pay raised ₹400 → ₹450" and, while bids
  are open, "Ask a different rate" (− / + in `bid_step`), then "You asked ₹450 · waiting for
  the farmer", or the farmer's refusal with the posted pay. `feature_bidding` is switched on by
  the bidding migration (admins can switch it off).
  Choices: contractors do not bid (they accept for their group); the "time ends" note does not
  promise a message, because phone alerts come with Phase 1 step 8.
- **Step 3 done** (map, screen 8): a Map button on home (worker and employer) opens a Google map
  around your village with a circle for the distance (2, 5 or 10 km: setting `map_radius_km`).
  Tabs Work / Workers (Vehicles once vehicles are on), a row of work types, and a card for the
  tapped pin: "View" opens that job; "Ask for workers" opens posting.
  Privacy choices: the map starts at your village or home pin, never live GPS; job pins are moved
  to a grid of about 500 m so the farm itself is not shown; workers appear only as a count per
  village, never names or numbers. The web version shows the same pins as a list (Google charges
  for maps on websites). The key comes from the GitHub secret `GOOGLE_MAPS_API_KEY`.
- **Step 4 done** (drivers, screen 13, hidden until step 7 switches `feature_vehicles` on):
  vehicle sign-up (auto / pickup / trolley, seats up to `vehicle_seats`, number, own rate per km
  between `fare_per_km_min` and `fare_per_km_max`), online / offline, a booking card with
  Accept / No, the trip's stops to tick (a mistaken tick can be undone; ticking the farm ends the
  trip), today's earnings and trips, "Show the road (GPS)" opening Google Maps to the next stop,
  and a call button. New tables `vehicles`, `driver_status`, `rides`, `ride_stops`.
  Choices: a booking goes to one chosen driver (step 5 lets the farmer pick); going online does
  not read the driver's location; the farmer's number is shown only after accepting; the tick note
  says "the farmer will see it in the app" (no message is sent until phone alerts exist).
- **Step 5 done** (book a vehicle, screen 11, hidden until step 7): on "Who is coming", a purple
  "Book vehicle" button opens screen 11: auto / pickup / trolley (the smallest that seats all the
  job's workers is chosen first), the village where workers wait (your village; "Change" to pick
  another) → the farm, and online drivers within `ride_search_km` with rating, minutes away
  (`ride_speed_kmh`) and fare (road km = straight km × `road_factor_pct`, at the driver's own rate,
  at least `fare_minimum`). Pickup is `ride_pickup_before_min` before work starts. After booking,
  "Who is coming" shows "Waiting for … to accept", then the driver, vehicle, pickup time, Call
  driver and Cancel vehicle, or "… said no. Book another driver." The job's accepted workers see a
  purple strip with the pickup time, place and vehicle, on home and on the job card, once the driver
  has accepted.
  Choices: one booking at a time per job; booking is for the farmer's current job only (a worker
  booking for themselves can come later); the fare is worked out on the server; workers do not see
  the fare; the driver's number is shown to the farmer only after accepting.
- **Step 6 done** (track the vehicle, screen 12, hidden until step 7): the worker's purple pickup
  strip (and "Track vehicle" on the farmer's card) opens screen 12: a map with the vehicle, the pickup
  and the farm, a black chip "In 7 min" (to the farm once picked up), the driver card with rating,
  vehicle, "6 of 10 seats taken" and a call button, the pickup time and place, and "I'm at pickup".
  The driver's screen counts "2 waiting" at the pickup. When the driver ticks the pickup, workers
  who said "I'm at pickup" get attendance "Vehicle" (screen 22); undoing the tick removes it unless
  the farmer already confirmed attendance.
  Privacy choices: the driver's phone sends its position every `ride_position_every_s` seconds only
  while the driver's screen is open during an accepted trip, from `ride_track_before_min` before
  pickup; only the latest position is kept, and it is deleted when the trip ends, is declined or
  cancelled; positions older than `ride_position_fresh_min` are not shown. Workers' locations are
  never sent ("I'm at pickup" is a button). The web version shows the chip and cards without a map.
  Also fixed: a plain card no longer merges the buttons inside it into one screen-reader item.
- **Step 7 done**: vehicles switched on (`feature_vehicles`, settings and migration). Home has a fourth
  **Driver** tab (big purple "Driver screen" and Map) while vehicles are on; a saved Driver tab
  falls back to Worker if vehicles are switched off. Employers get **Book vehicle** on home. The
  map's Vehicles tab shows online vehicles as a count per village and type (never a live position
  or a name), filtered by auto / pickup / trolley, with "Book". Field-test list:
  `docs/FIELD_TEST_PHASE2.md`.
  Choice: "Book vehicle" is for employers only (a booking belongs to the farmer's job; a contractor
  or worker booking for themselves needs its own rules and can come later).

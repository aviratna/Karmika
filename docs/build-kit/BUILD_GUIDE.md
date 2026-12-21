# Kaam Mitra (काम मित्र) — Build Guide

A simple job and labour-matching app for farmers, workers, drivers and small businesses in the Vidarbha region of Maharashtra, India.

This guide, together with the screen designs in `designs/`, is the full specification. Build what is written here. Where something is unclear, ask the owner rather than guess.

---

## 1. What the app does

- **Farmers and shop owners** post work: one-time, daily/seasonal, or permanent.
- **Workers** get alerts for nearby work, accept with one tap, check in at the farm, and get a receipt when the work ends.
- **Drivers** carry groups of workers to farms; workers can track the vehicle by GPS.
- **Both sides rate each other**, and repeated no-shows lead to a temporary block.
- **Permanent jobs** (shop helper, cattle shed, driver, watchman) show only identity-verified people.

### Who uses it
Many users have used a smartphone very little. Many read Marathi slowly or not at all. Phones are often cheap Android devices on weak 2G/3G networks. **Every design choice must work for these people.**

---

## 2. Design rules (apply to every screen)

1. **2 to 6 big choices per screen.** Never more.
2. **Pictures + Marathi words, no typing.** Use taps, number pads, and voice recording instead of text fields.
3. **Speaker button on every screen** (top right, light orange circle) reads the screen aloud in the chosen language. Use pre-recorded audio or text-to-speech.
4. **Small English line under Marathi text** on every important label (helps volunteers, admins and Hindi/English speakers).
5. **Touch targets at least 48 px; main buttons 64–84 px tall.**
6. **Colour meanings are fixed** (see 2.1). Green = yes / go. Red = cancel / danger only.
7. **Languages:** Marathi first, Hindi and English selectable on first launch (screen 1). All text must come from translation files, never hard-coded.
8. **Works offline** for check-in and check-out (save locally, sync later).
9. **App size small** (target under 15 MB) and fast on old Android phones.

### 2.1 Colours

| Name | Hex | Used for |
|---|---|---|
| Green (primary) | `#1E6B3A` | Workers, "yes", main actions, success |
| Dark green text | `#14502A` | Text on light green |
| Light green | `#E3F1E7` | Success backgrounds, icon circles |
| Orange | `#B45309` | Farmers / employers, money amounts |
| Dark orange text | `#9A4A07` | ₹ amounts, speaker icon |
| Light orange | `#FDEBD3` / `#FFF6E8` | Speaker button, notes |
| Purple | `#6D28D9` | Vehicles and drivers |
| Light purple | `#EDE7FB` | Vehicle backgrounds |
| Teal | `#0F766E` | Permanent jobs and verification |
| Light teal | `#E1F3F0` | Verification backgrounds |
| Red | `#B42318` | Cancel, complaints, danger, strikes |
| Light red | `#FDECEA` | Error backgrounds |
| Blue | `#1D4ED8` | "You are here" dot on maps only |
| Page background | `#FAF7F0` | All screens |
| Card | `#FFFFFF` with `#E5DFD0` 2 px border | Cards and tiles |
| Text | `#1C1C1C`, secondary `#4A4A4A` | |
| Disabled button | `#6B6B6B` with white text | |

### 2.2 Type
- Font: **Mukta** (Google Fonts; supports Devanagari and Latin). Weights 400, 600, 800.
- Screen title 24–26 px / 800. Big buttons 22–30 px / 800. Body 15–20 px. Small English lines 13–15 px.
- Never use text smaller than 12 px.

### 2.3 Common parts
- **Header:** round back button (52 px, white, left) · title + one-line English subtitle · speaker button (52 px, right).
- **Big choice tile:** white card, 2 px border; selected = filled with the role colour and white text, 3 px border.
- **Success banner:** light green, 2 px green border, check-circle icon, Marathi line + English line.
- **Icons:** simple line icons (stroke 2), never emoji.
- **Sample values** in designs (मजूर १, चालक १, [गाव], [नाव], ₹400, ₹300, 7:58, etc.) are placeholders. Replace with real data.

---

## 3. Screens

Each screen has a picture in `designs/screens/` and its exact source (layout, text, colours, sizes) in `designs/source/<Name>.dc.html`. Open the source file in a text editor to read exact styles. The source files are in a design-tool format (`<x-dc>` markup with `{{ }}` placeholders and a small script that shows demo behaviour); treat them as a reference, not as code to copy.

| # | File | Screen | Who |
|---|---|---|---|
| 1 | Main | Choose language | Everyone, first launch |
| 2 | Home | Home: "I need work" / "I need workers" / vehicle / driver | Everyone |
| 3 | WorkType | Pick work by picture | Worker |
| 4 | JobAlert | Job alert, accept | Worker |
| 5 | PostNeed | Ask for workers in 4 taps | Farmer |
| 6 | Responses | Who accepted + bids + timer | Farmer |
| 7 | RateTimer | Change price, allow bids, time limit | Farmer |
| 8 | Map | Map of nearby work / workers / vehicles | Everyone |
| 9 | Cancel | Cancel or reject work with reason | Both |
| 10 | NoShow | No-show warning / blocked | Worker (and farmer) |
| 11 | BookRide | Book a vehicle | Farmer or worker |
| 12 | RideTrack | Track vehicle on GPS | Worker |
| 13 | DriverHome | Driver's screen | Driver |
| 14 | JobKind | One-time / daily / permanent | Employer |
| 15 | PermanentPost | Hire permanent staff | Employer |
| 16 | Verify | Identity check (Aadhaar app QR + selfie) | Worker |
| 17 | Candidate | Verified candidate profile | Employer |
| 18 | Review | Rate after work (both sides) | Both |
| 19 | Feedback | Help, complaint, suggestion | Everyone |
| 20 | StartCode | Farmer shows start code | Farmer |
| 21 | CheckIn | Worker enters code + GPS check | Worker |
| 22 | GroupAttend | Group attendance | Farmer |
| 23 | Receipt | End of work: both confirm, SMS receipt | Both |

### Screen details

**1 · Choose language (Main).** App logo, "काम मित्र". Three big buttons: मराठी, हिंदी, English. Saved on device and in profile; changeable in settings.

**2 · Home.** Greeting. Two huge buttons filling most of the screen: green "मला काम पाहिजे" (I need work → 3) and orange "मला मजूर पाहिजे" (I need workers → 14). Row: purple "गाडी पाहिजे" (book vehicle → 11) and outlined "मी चालक" (I'm a driver → 13). Row: "बोलून सांगा" (speak your need — voice note to support team) and black "मदत कॉल" (call help line).

**3 · Pick work by picture (WorkType).** Teal banner "कायमचे काम हवे? ओळख पडताळा" → 16. Grid of 6 picture tiles: कापूस वेचणी (cotton picking), शेतमजुरी (farm work), फवारणी (spraying), ट्रॅक्टर चालक (tractor driver), बांधकाम (construction), माल लोडिंग (loading/unloading). Worker selects the kinds of work they want alerts for. The list of work types must be editable by admins.

**4 · Job alert (JobAlert).** Work type, number of workers needed, daily rate (very large), date/time, village + distance, farmer name + rating. Purple strip if transport is provided (pickup time and place → 12). Big green "मी येईन" (I'll come), "कॉल करा" (call farmer), "नको" (no). After accepting: success banner and link "शेतात पोहोचल्यावर हजेरी लावा" → 21.

**5 · Ask for workers (PostNeed).** Four steps on one screen: work type (3 tiles), how many (− / + counter, 1–50), when (आज / उद्या / परवा), pay per day (− / + in ₹50 steps). Big "पाठवा" (send). After sending → link to 6. Farm location comes from GPS / saved farm pin.

**6 · Who accepted (Responses).** Notification bar at top for new acceptances. "5 पैकी 3 निश्चित" (3 of 5 confirmed) with progress bars; bidding countdown. Tabs: स्वीकारले (accepted — list with rating, distance, jobs done, call button) and बोली (bids — worker's asked rate with ✓ / ✗). Accepting a bid moves that worker to the accepted list. Buttons: "काम सुरू करा" (start work → 20), "दर / वेळ बदला" (→ 7), "काम रद्द करा" (→ 9). Map icon → 8.

**7 · Price and time limit (RateTimer).** Change daily rate (− / + in ₹25). If lowered: warning that workers who already accepted will be asked again. Allow bids: हो / नाही. Time limit: 1 hour, 3 hours, 6 hours, until tomorrow morning. "बदल पाठवा" (send change).

**8 · Map.** Tabs: कामे (work, orange pins), मजूर (workers, green pins), गाड्या (vehicles, purple pins). Filter by type (changes per tab) and distance (2 / 5 / 10 km); dashed circle shows the radius. Tapping a pin shows a card at the bottom with details and an action (पहा → 4, बोलवा → 5, बुक करा → 11).

**9 · Cancel (Cancel).** Reasons as 4 big tiles, different for worker (personal work, unwell, got other work, no transport) and farmer (plan changed, rain, already have workers, crop not ready). Rule note about penalty-free window. Red "रद्द करा" enabled only after a reason is picked. The other side is notified immediately.

**10 · No-show warning (NoShow).** Strike dots (e.g. 2 of 3), explanation, rules list, "समजले" (I understand), and "चूक झाली? मदत कॉल करा" (mistake? call help). Blocked state shows the date the account opens again.

**11 · Book a vehicle (BookRide).** Vehicle type: ऑटो (4 seats), पिकअप (10), ट्रॉली (15). From (pickup point) → to (farm, from GPS). Nearby drivers with rating, minutes away, fare. "बुक करा · ₹fare". After booking, workers on that job get the pickup time.

**12 · Track vehicle (RideTrack).** Map with route, vehicle marker, your pickup point, farm. ETA chip ("७ मिनिटांत"). Driver card (name, rating, vehicle type and number, seats filled, call). Pickup time note. "मी पिकअपला आहे" (I'm at pickup) notifies the driver.

**13 · Driver's screen (DriverHome).** Online / offline switch. New booking card with fare, ✓ स्वीकारा / नको. Current trip: list of pickup stops; driver ticks each stop as workers get in (the farmer is told automatically, and this counts as attendance for those workers — see screen 22). Today's earnings and trip count. "रस्ता दाखवा (GPS)" opens navigation.

**14 · Kind of work (JobKind).** Three big cards: एकदाच (one-time → 5), रोजंदारी / हंगामी (daily / seasonal → 5), कायमचे काम (permanent → 15). Note: permanent jobs show only verified people.

**15 · Hire permanent staff (PermanentPost).** Role (6 tiles: shop, cattle/dairy, driver, watchman, warehouse, accounts), monthly salary (− / + in ₹500), timing (full day / half day / night), checks required: Aadhaar identity (always on, locked), police certificate (switch), two references (switch). "जाहिरात टाका" (post) → candidates (17).

**16 · Identity check (Verify).** Steps: 1 mobile OTP ✓ · 2 Aadhaar — consent checkbox first ("I agree to share name, photo and age only; Aadhaar number will not be stored"), then "आधार ॲपने QR शेअर करा" (share QR from the Aadhaar app); link for people without Aadhaar to use voter ID / ration card instead · 3 selfie matched to the ID photo · 4 police certificate upload (optional, for permanent jobs). Note that data can be deleted any time.

**17 · Verified candidate (Candidate).** Photo, name, age 18+, village, distance, Verified badge. Background check list (Aadhaar ✓, face match ✓, police certificate ✓, references 1/2). Rating, jobs done, no-shows. References with call buttons. "मुलाखतीला बोलवा" (invite to interview) / "पुढचा" (next). Note: shown with the candidate's consent.

**18 · Rate after work (Review).** Both sides rate. Three faces: छान / ठीक / वाईट (good / okay / bad). Quick-tap tags change with the face and who is rating (e.g. farmer→worker good: came on time, good work, hardworking, will hire again; worker→farmer bad: paid late, paid less, made to do extra work, bad behaviour). Optional voice comment. "वाईट" shows a link to file a complaint (→ 19). **Ratings are hidden until both sides have rated** (or 48 hours pass) so nobody can retaliate.

**19 · Help and complaints (Feedback).** Red bar: "धोका आहे? लगेच 112 ला कॉल करा" (danger? call 112) — dials 112. Categories: not paid, misbehaviour / unsafe, app problem, new idea. Voice recording. List of my complaints with status. Send. Call help centre.

**20 · Start code (StartCode).** Farmer sees GPS confirmation that they are at the farm and a large 4-digit code to read out to workers. Code changes every 10 minutes ("नवीन कोड" to refresh). Or scan the worker's QR. Button showing check-in count → 22.

**21 · Worker check-in (CheckIn).** GPS status ("शेताजवळ आहात ✓ · 60 मी."). Four code boxes and a big number pad. Wrong code → red message. Right code → "हजेरी लागली! सकाळी ७:५८" with time and place saved. (The dashed "4827" key in the design is a demo shortcut only — do not build it.)

**22 · Group attendance (GroupAttend).** Every worker on the job with how they checked in: कोड (entered code), गाडी (driver ticked pickup), तुम्ही (farmer marked manually — for workers without smartphones; still GPS-stamped from the farmer's phone), नाही (not here). Tap a row to mark/unmark manually. "हजेरी पक्की करा" (confirm attendance). Then "काम संपले" (work finished) → 23.

**23 · End of work (Receipt).** Start time (code ✓ GPS ✓), end time (farmer ✓ GPS ✓), total hours, place, amount. Worker taps बरोबर (correct) or चूक (wrong). Wrong → reason (time wrong, paid less, extra work) → dispute opened, support team calls both. Correct (or no answer in 3 hours) → SMS receipt sent to both phones, then rating screen (18).

---

## 4. Main flows

**Daily farm job**
Farmer: Home → 14 → 5 (post) → 6 (responses, bids) → 20 (start code) → 22 (attendance) → 23 (finish) → 18 (rate).
Worker: alert → 4 (accept) → [12 if vehicle] → 21 (check in) → 23 (confirm) → 18 (rate).

**Vehicle**
Farmer or worker: Home → 11 (book) → driver accepts on 13 → workers track on 12 → driver ticks stops on 13 → stops count as attendance on 22.

**Permanent job**
Employer: Home → 14 → 15 (post) → 17 (verified candidates) → interview.
Worker: 3 → 16 (verify) → sees permanent jobs.

**Problems**
Cancel: 6 or 4 → 9. No-show: automatic → 10. Dispute: 23 → support. Complaint: 18 or Home → 19.

---

## 5. Business rules

All numbers below are **starting values**. Store them in a settings table that admins can change without a new app release.

| Rule | Starting value |
|---|---|
| Start code length / change interval | 4 digits / every 10 minutes |
| Check-in allowed within | 200 m of the farm pin |
| Fake GPS (mock location) | Block check-in, show message, log it |
| No check-in after start time | Counted as no-show after 1 hour |
| Penalty-free cancel window | 6 hours or more before start |
| Late cancel or no-show | 1 strike |
| Strikes → block | 3 strikes = 3-day block |
| Strike forgiveness | 30 days of showing up clears 1 strike |
| End-of-work auto-accept | 3 hours with no answer = accepted |
| Rating reveal | After both sides rate, or 48 hours |
| Daily rate step / permanent salary step | ₹50 (post), ₹25 (change), ₹500 (monthly) |
| Workers per post | 1–50 |
| Bid time limits | 1 h, 3 h, 6 h, until next morning |
| Rate lowered after acceptance | Re-ask accepted workers to confirm |
| Complaint call-back promise | Within 24 hours (only if support can meet it) |
| Permanent jobs | Shown only to identity-verified workers |
| Location tracking | Only at check-in, check-out and while a ride is active. Never all day. |

---

## 6. Data model (starting point)

- **users**: id, phone (unique), name, language, roles (worker / farmer / employer / driver / admin), village, home location, photo, created_at, blocked_until, strikes, rating_avg, rating_count, jobs_done, no_shows.
- **verifications**: user_id, type (aadhaar_offline / face_match / police_certificate / reference), status, verified_name, age_over_18, photo_ref, provider_reference_id, consent_at, file_url, checked_by, checked_at. **Never store the Aadhaar number.**
- **farms / places**: id, owner_id, name, location (lat/lng), geofence radius.
- **work_types**: id, name_mr, name_hi, name_en, icon, category (daily / permanent). Admin-editable.
- **jobs**: id, employer_id, kind (one_time / daily / permanent), work_type_id, workers_needed, date, start_time, rate, rate_unit (day / month), shift, place_id, bidding_allowed, bid_closes_at, required_checks, transport_provided, status.
- **job_responses**: job_id, worker_id, status (accepted / bid / rejected / cancelled), bid_amount, responded_at.
- **attendance**: job_id, worker_id, check_in_at, check_in_lat/lng, method (code / qr / vehicle / manual), mock_location_flag, check_out_at, check_out_lat/lng, synced_at.
- **receipts**: job_id, worker_id, start_at, end_at, hours, amount, worker_response (correct / wrong / auto), dispute_reason, sms_sent_at.
- **cancellations**: job_id, user_id, side, reason, hours_before_start, strike_given.
- **strikes**: user_id, reason, job_id, created_at, cleared_at.
- **ratings**: job_id, from_user, to_user, face (good / ok / bad), tags, voice_note_url, revealed_at.
- **complaints**: id, user_id, job_id, category, voice_note_url, status, notes, handled_by.
- **vehicles**: id, driver_id, type (auto / pickup / trolley), seats, number.
- **rides**: id, vehicle_id, job_id, booked_by, fare, pickup_place, drop_place, status, eta.
- **ride_stops**: ride_id, order, place, workers_count, ticked_at.
- **settings**: key, value (all numbers from section 5).

Geo queries ("work within 5 km") need a database with geographic search (for example PostgreSQL with PostGIS).

---

## 7. Integrations

| Need | Notes |
|---|---|
| Login | Phone number + OTP. No passwords, no email. |
| SMS (OTP, receipts) | In India, business SMS must be registered on the telecom **DLT** system (sender ID and message templates) before sending. Use an Indian SMS provider. Receipts must also reach feature phones. |
| Push notifications | Job alerts, acceptances, bids, ride updates. Fall back to SMS for important ones. |
| Maps & GPS | Map tiles, distance, geofence, route for rides. Detect mock-location apps on Android. |
| Voice | Speaker button audio (Marathi, Hindi, English). Voice notes for complaints/ratings (store as audio files). |
| Phone calls | Use `tel:` links. Later, consider masked numbers so phone numbers are not exposed. |
| Aadhaar | **Offline verification** using the Aadhaar app QR, after registering as an Offline Verification Seeking Entity (OVSE) with UIDAI. Until approval, keep this step "coming soon" and use manual document checks by the support team. Always offer an alternative ID. |
| Police certificate | Worker uploads the certificate (from Maharashtra Police / Aaple Sarkar). Admin checks it manually. |
| Face match | Selfie compared with the verified ID photo. Use a reputable provider; keep it optional until tested. |
| Feature phones (later) | Missed-call / IVR system so workers without smartphones can register and accept work. |
| Payments (later) | Not in version 1. Workers are paid directly by the farmer; the receipt records the amount. |

---

## 8. Privacy, safety and law

- Follow India's Digital Personal Data Protection Act and Rules (consent screens, clear purpose, data security, deletion on request). Full compliance is required by about mid-2027; build it in from day one.
- Ask for consent in plain Marathi before collecting location, photos, voice and identity data.
- **Do not store Aadhaar numbers or Aadhaar card images.**
- Location only at check-in, check-out and during an active ride.
- Users can delete their account and data from settings.
- Verification reports are shown to employers only with the candidate's consent.
- 112 emergency button on the help screen.
- Get a lawyer to review the Aadhaar, data and terms before launch.

---

## 9. Suggested tech (confirm current versions before starting)

- **Mobile app:** Flutter or React Native, **Android first**; the same codebase should also produce a web version for testing. Must run well on low-end Android phones and support offline check-in.
- **Backend:** a managed service such as Supabase (PostgreSQL + PostGIS + phone auth + storage) or Firebase. Keep business rules on the server, not only in the app.
- **Admin web dashboard** for the owner's team: users, verifications to approve, complaints and disputes (with GPS/time evidence side by side), no-show/strike management, settings, work types.
- **Translations:** Marathi, Hindi, English files from day one.

---

## 10. Build in phases

**Phase 1 — core daily work (first release)**
Screens 1, 2, 3, 4, 5, 6, 9, 10, 18, 19, 20, 21, 22, 23. Phone OTP login, translations, push + SMS, GPS check-in with offline sync, receipts, ratings, strikes, admin dashboard for complaints and disputes.

**Phase 2 — more control and vehicles**
Screens 7, 8, 11, 12, 13. Bidding and time limits, map, vehicle booking, driver app mode, ride tracking.

**Phase 3 — permanent jobs and verification**
Screens 14, 15, 16, 17. Aadhaar offline verification (after UIDAI approval), police certificate upload, references, face match.

**Phase 4 — reach everyone**
Missed-call / IVR for feature phones, masked calling, payments.

---

## 11. Testing checklist

- Works on a cheap Android phone (2 GB RAM) on a slow network.
- Marathi text renders correctly everywhere (Devanagari conjuncts, Marathi numerals where shown).
- Check-in works with no internet and syncs later.
- Fake GPS app is detected.
- All rules in section 5 behave as written, and changing a setting changes the behaviour.
- Speaker button works on every screen.
- Test with 5–10 real farmers and workers in a village before launch; watch where they hesitate.

---

## 12. Open decisions for the owner

- App name final? ("Kaam Mitra / काम मित्र" is the working name.)
- Which villages / taluka for the first trial?
- Help-line number and support team hours.
- Pricing: free for workers; fee for employers per verified permanent hire? Fee for vehicle bookings?
- Exact values for the rules in section 5 after field testing.

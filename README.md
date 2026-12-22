# Kaam Mitra (काम मित्र)

A simple job and labour-matching app for farmers, workers, drivers and small shop owners in Vidarbha, Maharashtra.

- `docs/build-kit/BUILD_GUIDE.md` — the full specification.
- `docs/build-kit/designs/screens/` — a picture of each of the 23 screens.
- `docs/build-kit/designs/source/` — design-tool source for each screen (reference only).

## Project folders
- `app/` — the Flutter app (Android + web). Text is in `app/lib/l10n/app_mr.arb`, `app_hi.arb`, `app_en.arb`.
- `docs/PHASE1_PLAN.md` — the Phase 1 plan and what is done.
- `supabase/` — the database: tables, access rules, starting values and checks. Explained in `docs/DATABASE.md`.
- `scripts/db_test.sh` — builds a test database and runs the database checks.
- `site/index.html` — the info page of the website (Marathi, Hindi, English).
- `admin/` — the admin stats page for the team (`docs/ADMIN.md`).
- `supabase/functions/speech-to-text/` — speak-to-type through Sarvam AI (`docs/ADMIN.md`).

## Website

GitHub publishes the website from the main branch (Actions → **Website**):

- `https://aviratna.github.io/Karmika/` — info page about the app, with the Android download.
- `https://aviratna.github.io/Karmika/admin/` — admin stats page (admins only; see `docs/ADMIN.md`).
- `https://aviratna.github.io/Karmika/app/` — the app in the browser (uses the real database once the `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` repository variables are set).

One-time setup: **Settings → Pages → Source: GitHub Actions**. The Android download
(`kaam-mitra.apk`) is refreshed by every **App build** on main.

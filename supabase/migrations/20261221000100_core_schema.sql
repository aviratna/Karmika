-- Kaam Mitra · core tables (BUILD_GUIDE section 6, Phase 1 parts).
--
-- Privacy rules built into this file:
--   * There is no column anywhere for an Aadhaar number or an Aadhaar card
--     image. Verifications keep only the result (passed / failed), never
--     the number.
--   * Location columns exist only for check-in, check-out, farm pins,
--     villages and the worker's chosen home point. Nothing tracks people.
--   * The e-Shram UAN is optional and must be exactly 12 digits.
--
-- Rule numbers (200 m, 3 strikes, 6 hours ...) are NOT written here. They
-- live in the settings table (see the default-data migration).

create extension if not exists postgis with schema extensions;
create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------------
-- Lists of allowed values
-- ---------------------------------------------------------------------
create type public.app_language as enum ('mr', 'hi', 'en');
create type public.user_role as enum ('worker', 'farmer', 'employer', 'driver');
create type public.work_category as enum ('daily', 'permanent');
create type public.job_kind as enum ('one_time', 'daily', 'permanent');
create type public.rate_unit as enum ('day', 'month');
create type public.job_status as enum ('open', 'filled', 'started', 'finished', 'cancelled');
create type public.response_status as enum ('accepted', 'bid', 'declined', 'rejected', 'cancelled');
create type public.attend_method as enum ('code', 'qr', 'vehicle', 'manual');
create type public.receipt_answer as enum ('correct', 'wrong', 'auto');
create type public.side as enum ('worker', 'farmer');
create type public.rating_face as enum ('good', 'ok', 'bad');
create type public.complaint_category as enum ('pay', 'behave', 'app', 'idea');
create type public.complaint_status as enum ('received', 'checking', 'solved');
create type public.verification_type as enum
  ('aadhaar_offline', 'face_match', 'police_certificate', 'reference', 'other_id');
create type public.verification_status as enum ('pending', 'approved', 'rejected');
create type public.consent_purpose as enum
  ('core', 'location', 'voice', 'photo', 'identity', 'share_verification');

-- ---------------------------------------------------------------------
-- Settings: every rule number from section 5. Admins change these in the
-- admin website; the app and the server rules read them from here.
-- ---------------------------------------------------------------------
create table public.settings (
  key          text primary key check (key ~ '^[a-z0-9_]+$'),
  value        jsonb not null,
  description  text not null default '',
  min_value    numeric,
  max_value    numeric,
  is_public    boolean not null default true,  -- false = only the server reads it
  updated_at   timestamptz not null default now(),
  updated_by   uuid
);

create table public.settings_history (
  id          bigint generated always as identity primary key,
  key         text not null,
  old_value   jsonb,
  new_value   jsonb,
  changed_by  uuid,
  changed_at  timestamptz not null default now()
);

-- Read a setting; fails loudly if it is missing so a typo never turns into
-- a silent default.
create or replace function public.setting(p_key text) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare v jsonb;
begin
  select s.value into v from public.settings s where s.key = p_key;
  if v is null then
    raise exception 'missing setting: %', p_key using errcode = 'P0002';
  end if;
  return v;
end $$;

create or replace function public.setting_int(p_key text) returns integer
language sql stable set search_path = '' as $$ select (public.setting(p_key))::text::integer $$;

create or replace function public.setting_bool(p_key text) returns boolean
language sql stable set search_path = '' as $$ select (public.setting(p_key))::text::boolean $$;

create or replace function public.setting_text(p_key text) returns text
language sql stable set search_path = '' as $$ select public.setting(p_key) #>> '{}' $$;

-- ---------------------------------------------------------------------
-- Places people live and work
-- ---------------------------------------------------------------------
create table public.villages (
  id        text primary key,
  name_mr   text not null,
  name_hi   text not null,
  name_en   text not null,
  taluka    text not null default '',
  district  text not null default '',
  location  extensions.geography(point, 4326),
  active    boolean not null default true,
  sort      integer not null default 0
);

create table public.work_types (
  id        text primary key check (id ~ '^[a-z0-9_]+$'),
  name_mr   text not null,
  name_hi   text not null,
  name_en   text not null,
  short_mr  text not null,
  short_hi  text not null,
  short_en  text not null,
  icon      text not null,
  category  public.work_category not null default 'daily',
  sort      integer not null default 0,
  active    boolean not null default true
);

-- ---------------------------------------------------------------------
-- People ("users" in the guide). One row per login. Created automatically
-- when someone signs in for the first time.
-- ---------------------------------------------------------------------
create table public.profiles (
  id              uuid primary key references auth.users (id) on delete cascade,
  phone           text not null unique check (phone ~ '^\+91[6-9][0-9]{9}$'),
  name            text not null default '' check (char_length(name) <= 80),
  language        public.app_language not null default 'mr',
  roles           public.user_role[] not null default '{worker}',
  village_id      text references public.villages (id),
  -- A point the person chooses (their village or home) for "work near me".
  -- Not live tracking.
  home_location   extensions.geography(point, 4326),
  photo_path      text,
  -- Optional e-Shram Universal Account Number. 12 digits. NOT Aadhaar.
  e_shram_uan     text check (e_shram_uan ~ '^[0-9]{12}$'),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  -- Kept up to date by the server rules (step 5); people cannot edit these.
  blocked_until   timestamptz,
  strikes         integer not null default 0 check (strikes >= 0),
  rating_avg      numeric(3, 2),
  rating_count    integer not null default 0,
  jobs_done       integer not null default 0,
  no_shows        integer not null default 0
);

-- Kinds of work a worker wants alerts for (screen 3).
create table public.worker_work_types (
  user_id       uuid not null references public.profiles (id) on delete cascade,
  work_type_id  text not null references public.work_types (id) on delete cascade,
  primary key (user_id, work_type_id)
);

-- Team members who may use the admin website.
create table public.admins (
  user_id     uuid primary key references public.profiles (id) on delete cascade,
  added_at    timestamptz not null default now()
);

-- Consent records (privacy law): what was agreed, which wording, when.
create table public.consents (
  id            bigint generated always as identity primary key,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  purpose       public.consent_purpose not null,
  text_version  text not null,
  given_at      timestamptz not null default now(),
  withdrawn_at  timestamptz
);

-- Identity checks (used from Phase 3). Only the RESULT is kept.
-- There is deliberately no column for an Aadhaar number or card image.
create table public.verifications (
  id                     uuid primary key default gen_random_uuid(),
  user_id                uuid not null references public.profiles (id) on delete cascade,
  type                   public.verification_type not null,
  status                 public.verification_status not null default 'pending',
  verified_name          text,
  age_over_18            boolean,
  photo_ref              text,
  provider_reference_id  text,
  consent_at             timestamptz not null,
  -- Police certificate or other non-Aadhaar document only.
  file_path              text,
  checked_by             uuid references public.profiles (id) on delete set null,
  checked_at             timestamptz,
  created_at             timestamptz not null default now(),
  constraint no_aadhaar_files check (type <> 'aadhaar_offline' or file_path is null)
);

-- ---------------------------------------------------------------------
-- Farms and jobs
-- ---------------------------------------------------------------------
create table public.places (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null references public.profiles (id) on delete cascade,
  name        text not null default '' check (char_length(name) <= 80),
  village_id  text references public.villages (id),
  location    extensions.geography(point, 4326) not null,
  -- Empty = use the checkin_radius_m setting.
  geofence_m  integer check (geofence_m > 0),
  created_at  timestamptz not null default now()
);

create table public.jobs (
  id                 uuid primary key default gen_random_uuid(),
  employer_id        uuid not null references public.profiles (id) on delete cascade,
  kind               public.job_kind not null default 'one_time',
  work_type_id       text not null references public.work_types (id),
  workers_needed     integer not null check (workers_needed > 0),
  starts_at          timestamptz not null,
  rate               integer not null check (rate > 0),
  rate_unit          public.rate_unit not null default 'day',
  shift              text,
  place_id           uuid not null references public.places (id),
  bidding_allowed    boolean not null default false,
  bid_closes_at      timestamptz,
  required_checks    public.verification_type[] not null default '{}',
  transport_provided boolean not null default false,
  status             public.job_status not null default 'open',
  -- Secret used to make the 4-digit start code. Only the farmer and the
  -- accepted workers can read it (through a server function), never the
  -- public list of jobs.
  start_code_secret  text not null default encode(extensions.gen_random_bytes(16), 'hex'),
  created_at         timestamptz not null default now(),
  started_at         timestamptz,
  finished_at        timestamptz,
  cancelled_at       timestamptz
);

create table public.job_responses (
  job_id        uuid not null references public.jobs (id) on delete cascade,
  worker_id     uuid not null references public.profiles (id) on delete cascade,
  status        public.response_status not null,
  bid_amount    integer check (bid_amount > 0),
  -- Rate the worker agreed to (to re-ask if the farmer lowers it).
  agreed_rate   integer,
  responded_at  timestamptz not null default now(),
  primary key (job_id, worker_id)
);

-- One row per worker per job. Written by the server rules.
create table public.attendance (
  id                   uuid primary key default gen_random_uuid(),
  job_id               uuid not null references public.jobs (id) on delete cascade,
  worker_id            uuid not null references public.profiles (id) on delete cascade,
  method               public.attend_method not null,
  check_in_at          timestamptz,
  check_in_location    extensions.geography(point, 4326),
  check_in_accuracy_m  integer,
  mock_location_flag   boolean not null default false,
  check_out_at         timestamptz,
  check_out_location   extensions.geography(point, 4326),
  marked_by            uuid references public.profiles (id) on delete set null,
  absent               boolean not null default false,
  confirmed_at         timestamptz,
  -- Offline check-in: when the phone recorded it vs when it reached us.
  device_time          timestamptz,
  synced_at            timestamptz not null default now(),
  unique (job_id, worker_id)
);

-- Every check-in try, kept for disputes (wrong code, too far, fake GPS).
create table public.checkin_attempts (
  id              bigint generated always as identity primary key,
  job_id          uuid not null references public.jobs (id) on delete cascade,
  worker_id       uuid not null references public.profiles (id) on delete cascade,
  attempted_at    timestamptz not null default now(),
  device_time     timestamptz,
  location        extensions.geography(point, 4326),
  accuracy_m      integer,
  distance_m      integer,
  mock_location   boolean not null default false,
  code_ok         boolean,
  result          text not null
);

create table public.receipts (
  id               uuid primary key default gen_random_uuid(),
  job_id           uuid not null references public.jobs (id) on delete cascade,
  worker_id        uuid not null references public.profiles (id) on delete cascade,
  start_at         timestamptz not null,
  end_at           timestamptz not null,
  minutes          integer not null check (minutes >= 0),
  amount           integer not null check (amount >= 0),
  worker_response  public.receipt_answer,
  dispute_reason   text,
  responded_at     timestamptz,
  sms_sent_at      timestamptz,
  created_at       timestamptz not null default now(),
  unique (job_id, worker_id),
  check (end_at >= start_at)
);

create table public.cancellations (
  id                  bigint generated always as identity primary key,
  job_id              uuid not null references public.jobs (id) on delete cascade,
  user_id             uuid not null references public.profiles (id) on delete cascade,
  side                public.side not null,
  reason              text not null,
  hours_before_start  numeric(6, 2) not null,
  strike_given        boolean not null default false,
  created_at          timestamptz not null default now()
);

create table public.strikes (
  id          bigint generated always as identity primary key,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  reason      text not null check (reason in ('no_show', 'late_cancel', 'admin')),
  job_id      uuid references public.jobs (id) on delete set null,
  created_at  timestamptz not null default now(),
  cleared_at  timestamptz,
  cleared_by  uuid references public.profiles (id) on delete set null,
  clear_note  text
);

create table public.ratings (
  id              uuid primary key default gen_random_uuid(),
  job_id          uuid not null references public.jobs (id) on delete cascade,
  from_user       uuid not null references public.profiles (id) on delete cascade,
  to_user         uuid not null references public.profiles (id) on delete cascade,
  face            public.rating_face not null,
  tags            text[] not null default '{}',
  voice_note_path text,
  created_at      timestamptz not null default now(),
  -- Set when both sides have rated, or after rating_reveal_hours.
  revealed_at     timestamptz,
  unique (job_id, from_user, to_user),
  check (from_user <> to_user)
);

create table public.complaints (
  id               uuid primary key default gen_random_uuid(),
  number           bigint generated always as identity unique,
  user_id          uuid not null references public.profiles (id) on delete cascade,
  job_id           uuid references public.jobs (id) on delete set null,
  category         public.complaint_category not null,
  voice_note_path  text,
  status           public.complaint_status not null default 'received',
  notes            text not null default '',
  handled_by       uuid references public.profiles (id) on delete set null,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- Indexes for the common questions
-- ---------------------------------------------------------------------
create index places_location_idx on public.places using gist (location);
create index profiles_home_idx on public.profiles using gist (home_location);
create index villages_location_idx on public.villages using gist (location);
create index jobs_open_idx on public.jobs (status, starts_at);
create index jobs_employer_idx on public.jobs (employer_id, starts_at desc);
create index job_responses_worker_idx on public.job_responses (worker_id);
create index attendance_worker_idx on public.attendance (worker_id);
create index checkin_attempts_job_idx on public.checkin_attempts (job_id, worker_id);
create index receipts_worker_idx on public.receipts (worker_id);
create index receipts_pending_idx on public.receipts (created_at) where worker_response is null;
create index strikes_active_idx on public.strikes (user_id) where cleared_at is null;
create index ratings_to_idx on public.ratings (to_user);
create index complaints_user_idx on public.complaints (user_id, created_at desc);
create index complaints_open_idx on public.complaints (status, created_at);
create index worker_work_types_type_idx on public.worker_work_types (work_type_id);
create index consents_user_idx on public.consents (user_id);
create index verifications_user_idx on public.verifications (user_id);

-- ---------------------------------------------------------------------
-- Small automatic helpers
-- ---------------------------------------------------------------------
create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end $$;

create trigger profiles_touch before update on public.profiles
  for each row execute function public.touch_updated_at();
create trigger complaints_touch before update on public.complaints
  for each row execute function public.touch_updated_at();

create or replace function public.log_setting_change() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.updated_at := now();
  new.updated_by := auth.uid();
  insert into public.settings_history (key, old_value, new_value, changed_by)
  values (new.key, case when tg_op = 'UPDATE' then old.value end, new.value, auth.uid());
  return new;
end $$;

create trigger settings_log before insert or update on public.settings
  for each row execute function public.log_setting_change();

-- Make a profile row the first time someone logs in with their phone.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.phone is not null then
    insert into public.profiles (id, phone)
    values (new.id, case when new.phone like '+%' then new.phone else '+' || new.phone end)
    on conflict (id) do nothing;
  end if;
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Stop impossible setting values (for example 0 strikes or a 5 km radius
-- typed by mistake) and stop a number turning into text.
create or replace function public.check_setting_value() returns trigger
language plpgsql set search_path = '' as $$
declare n numeric;
begin
  if tg_op = 'UPDATE' and jsonb_typeof(new.value) <> jsonb_typeof(old.value) then
    raise exception 'setting % must stay a %', new.key, jsonb_typeof(old.value)
      using errcode = '22023';
  end if;
  if jsonb_typeof(new.value) = 'number' then
    n := (new.value)::text::numeric;
    if (new.min_value is not null and n < new.min_value)
       or (new.max_value is not null and n > new.max_value) then
      raise exception 'setting % must be between % and %', new.key, new.min_value, new.max_value
        using errcode = '22023';
    end if;
  end if;
  return new;
end $$;

create trigger settings_check before insert or update on public.settings
  for each row execute function public.check_setting_value();

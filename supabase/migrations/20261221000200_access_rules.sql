-- Kaam Mitra · who may see and change what (row-level security).
--
-- Default: nobody can do anything. Each permission below is opened on
-- purpose. Changes that involve rules (accepting work, check-in, strikes,
-- receipts, ratings) go through server functions added in step 5, so the
-- app cannot skip a rule.

-- Start from zero for the app's roles.
revoke all on all tables in schema public from anon, authenticated;
revoke all on all functions in schema public from anon, authenticated, public;
revoke all on all sequences in schema public from anon, authenticated;

alter table public.settings            enable row level security;
alter table public.settings_history    enable row level security;
alter table public.villages            enable row level security;
alter table public.work_types          enable row level security;
alter table public.profiles            enable row level security;
alter table public.worker_work_types   enable row level security;
alter table public.admins              enable row level security;
alter table public.consents            enable row level security;
alter table public.verifications       enable row level security;
alter table public.places              enable row level security;
alter table public.jobs                enable row level security;
alter table public.job_responses       enable row level security;
alter table public.attendance          enable row level security;
alter table public.checkin_attempts    enable row level security;
alter table public.receipts            enable row level security;
alter table public.cancellations       enable row level security;
alter table public.strikes             enable row level security;
alter table public.ratings             enable row level security;
alter table public.complaints          enable row level security;

-- ---------------------------------------------------------------------
-- Helper checks (run with owner rights so they can look across tables)
-- ---------------------------------------------------------------------
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.admins a where a.user_id = auth.uid())
$$;

-- True if the signed-in person is the farmer of this job.
create or replace function public.is_job_employer(p_job uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.jobs j where j.id = p_job and j.employer_id = auth.uid())
$$;

-- True if the signed-in person has accepted this job.
create or replace function public.is_job_worker(p_job uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.job_responses r
    where r.job_id = p_job and r.worker_id = auth.uid() and r.status = 'accepted'
  )
$$;

-- True if the signed-in person answered this job in any way.
create or replace function public.has_responded(p_job uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.job_responses r where r.job_id = p_job and r.worker_id = auth.uid()
  )
$$;

-- True if two people share a job as farmer + accepted worker.
create or replace function public.share_job(p_other uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.jobs j join public.job_responses r on r.job_id = j.id
    where r.status = 'accepted'
      and ((j.employer_id = auth.uid() and r.worker_id = p_other)
        or (j.employer_id = p_other and r.worker_id = auth.uid()))
  )
$$;

grant execute on function public.is_admin(), public.is_job_employer(uuid),
  public.is_job_worker(uuid), public.has_responded(uuid), public.share_job(uuid) to authenticated;

-- ---------------------------------------------------------------------
-- Settings, villages, work types: everyone can read; admins change.
-- The app needs settings before login (OTP length, help-line number).
-- ---------------------------------------------------------------------
grant select on public.settings to anon, authenticated;
grant update (value) on public.settings to authenticated;
create policy settings_read on public.settings for select
  using (is_public or public.is_admin());
create policy settings_admin_update on public.settings for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

grant select on public.settings_history to authenticated;
create policy settings_history_admin on public.settings_history for select to authenticated
  using (public.is_admin());

grant execute on function public.setting(text), public.setting_int(text),
  public.setting_bool(text), public.setting_text(text) to authenticated;

grant select on public.villages, public.work_types to anon, authenticated;
grant insert, update on public.villages, public.work_types to authenticated;
create policy villages_read on public.villages for select using (active or public.is_admin());
create policy villages_admin_insert on public.villages for insert to authenticated
  with check (public.is_admin());
create policy villages_admin_update on public.villages for update to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy work_types_read on public.work_types for select using (active or public.is_admin());
create policy work_types_admin_insert on public.work_types for insert to authenticated
  with check (public.is_admin());
create policy work_types_admin_update on public.work_types for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------------
-- Profiles: you see and edit your own. Others see only the safe public
-- part through the "people" view below (no phone number).
-- ---------------------------------------------------------------------
grant select on public.profiles to authenticated;
grant update (name, language, roles, village_id, home_location, photo_path, e_shram_uan)
  on public.profiles to authenticated;
create policy profiles_own_read on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
create policy profiles_own_update on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

-- Public card for a person: name, village, rating, jobs done. No phone,
-- no UAN, no location. Runs with owner rights on purpose so it can show
-- other people's public fields while profiles stays private.
create view public.people with (security_barrier = true) as
  select p.id, p.name, p.village_id, p.roles, p.rating_avg, p.rating_count,
         p.jobs_done, p.no_shows, p.photo_path
  from public.profiles p;
grant select on public.people to authenticated;

-- Phone number of the other person, only while you share an accepted job
-- (so the call button works). Everyone else gets nothing.
create or replace function public.contact_phone(p_other uuid) returns text
language sql stable security definer set search_path = '' as $$
  select p.phone from public.profiles p
  where p.id = p_other and (public.share_job(p_other) or public.is_admin())
$$;
grant execute on function public.contact_phone(uuid) to authenticated;

grant select, insert, delete on public.worker_work_types to authenticated;
create policy wwt_own_read on public.worker_work_types for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy wwt_own_insert on public.worker_work_types for insert to authenticated
  with check (user_id = auth.uid());
create policy wwt_own_delete on public.worker_work_types for delete to authenticated
  using (user_id = auth.uid());

-- Admin list: admins see it; only the project owner adds people (in the
-- Supabase dashboard), never through the app.
grant select on public.admins to authenticated;
create policy admins_read on public.admins for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

grant select, insert on public.consents to authenticated;
grant update (withdrawn_at) on public.consents to authenticated;
create policy consents_own_read on public.consents for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy consents_own_insert on public.consents for insert to authenticated
  with check (user_id = auth.uid() and withdrawn_at is null);
create policy consents_own_withdraw on public.consents for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select on public.verifications to authenticated;
grant update (status, checked_by, checked_at, verified_name, age_over_18)
  on public.verifications to authenticated;
create policy verifications_own_read on public.verifications for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy verifications_admin_update on public.verifications for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------------
-- Farms and jobs
-- ---------------------------------------------------------------------
grant select, insert on public.places to authenticated;
grant update (name, village_id, location) on public.places to authenticated;
create policy places_read on public.places for select to authenticated
  using (owner_id = auth.uid() or public.is_admin()
    or exists (select 1 from public.jobs j where j.place_id = places.id and public.is_job_worker(j.id)));
create policy places_own_insert on public.places for insert to authenticated
  with check (owner_id = auth.uid());
create policy places_own_update on public.places for update to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());

-- Every column except the start-code secret.
grant select (id, employer_id, kind, work_type_id, workers_needed, starts_at, rate, rate_unit,
  shift, place_id, bidding_allowed, bid_closes_at, required_checks, transport_provided,
  status, created_at, started_at, finished_at, cancelled_at) on public.jobs to authenticated;
create policy jobs_read on public.jobs for select to authenticated
  using (employer_id = auth.uid() or status = 'open' or public.has_responded(id)
    or public.is_admin());
-- Posting, changing and cancelling jobs go through server functions
-- (step 5) so the limits in settings are always applied.

-- The start-code secret: only the farmer and accepted workers, so both
-- phones can make the same code without internet.
create or replace function public.job_start_code_secret(p_job uuid) returns text
language plpgsql stable security definer set search_path = '' as $$
declare v text;
begin
  select j.start_code_secret into v from public.jobs j
  where j.id = p_job
    and (j.employer_id = auth.uid()
      or exists (select 1 from public.job_responses r
                 where r.job_id = j.id and r.worker_id = auth.uid() and r.status = 'accepted'));
  if v is null then
    raise exception 'not allowed' using errcode = '42501';
  end if;
  return v;
end $$;
grant execute on function public.job_start_code_secret(uuid) to authenticated;

grant select on public.job_responses to authenticated;
create policy responses_read on public.job_responses for select to authenticated
  using (worker_id = auth.uid() or public.is_job_employer(job_id) or public.is_admin());

grant select on public.attendance to authenticated;
create policy attendance_read on public.attendance for select to authenticated
  using (worker_id = auth.uid() or public.is_job_employer(job_id) or public.is_admin());

grant select on public.checkin_attempts to authenticated;
create policy attempts_admin_read on public.checkin_attempts for select to authenticated
  using (public.is_admin());

grant select on public.receipts to authenticated;
create policy receipts_read on public.receipts for select to authenticated
  using (worker_id = auth.uid() or public.is_job_employer(job_id) or public.is_admin());

grant select on public.cancellations to authenticated;
create policy cancellations_read on public.cancellations for select to authenticated
  using (user_id = auth.uid() or public.is_job_employer(job_id) or public.is_admin());

grant select on public.strikes to authenticated;
grant update (cleared_at, cleared_by, clear_note) on public.strikes to authenticated;
create policy strikes_read on public.strikes for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy strikes_admin_update on public.strikes for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Ratings: you always see what you gave. You see what you received only
-- after it is revealed (both sides rated, or the waiting time passed).
grant select on public.ratings to authenticated;
create policy ratings_read on public.ratings for select to authenticated
  using (from_user = auth.uid()
    or (to_user = auth.uid() and revealed_at is not null and revealed_at <= now())
    or public.is_admin());

-- Complaints: you send and see your own; the support team handles them.
grant select on public.complaints to authenticated;
grant insert (user_id, job_id, category, voice_note_path) on public.complaints to authenticated;
grant update (status, notes, handled_by) on public.complaints to authenticated;
create policy complaints_read on public.complaints for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy complaints_own_insert on public.complaints for insert to authenticated
  with check (user_id = auth.uid()
    and (job_id is null or public.is_job_employer(job_id) or public.is_job_worker(job_id)));
create policy complaints_admin_update on public.complaints for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------------
-- Final lock. Supabase automatically gives new tables, views and
-- functions to every role; take back everything not granted on purpose
-- above. (A plain view would otherwise let people WRITE through it.)
-- ---------------------------------------------------------------------
revoke all on public.people from anon, authenticated;
grant select on public.people to authenticated;

revoke execute on all functions in schema public from public, anon;
-- Read rules for settings / villages / work types ask "is this an admin?";
-- before login the answer is simply no.
grant execute on function public.is_admin() to anon;
revoke execute on function public.touch_updated_at(), public.log_setting_change(), public.check_setting_value(),
  public.handle_new_user() from authenticated;

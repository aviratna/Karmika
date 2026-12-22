-- Kaam Mitra · server rules (BUILD_GUIDE section 5).
--
-- The app asks the server to do things through these functions. Each one
-- checks the rules, using numbers from the settings table, so a changed or
-- old app cannot skip a rule.
--
-- Error codes the app understands (shown to people as friendly text):
--   KM001 not signed in            KM002 account blocked
--   KM003 value outside the limits KM004 job not open / full / finished
--   KM009 not your job             KM010 wrong time for this
-- Check-in never fails with an error: it answers with a result instead, so
-- every try (wrong code, too far, fake GPS) is kept for disputes.

alter table public.job_responses
  add column needs_reconfirm boolean not null default false,
  add column reconfirm_by timestamptz;

-- ---------------------------------------------------------------------
-- Small helpers
-- ---------------------------------------------------------------------
create or replace function public._me() returns uuid
language plpgsql stable set search_path = '' as $$
declare v uuid := auth.uid();
begin
  if v is null then
    raise exception 'not signed in' using errcode = 'KM001';
  end if;
  return v;
end $$;

create or replace function public._require_not_blocked(p_user uuid) returns void
language plpgsql stable set search_path = '' as $$
declare v timestamptz;
begin
  select blocked_until into v from public.profiles where id = p_user;
  if v is not null and v > now() then
    raise exception 'blocked until %', v using errcode = 'KM002';
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Start code (must give exactly the same digits as app/lib/core/start_code.dart)
-- HMAC-SHA256(secret, window as 8 bytes | salt as 8 bytes), then the
-- standard one-time-password truncation.
-- ---------------------------------------------------------------------
create or replace function public.start_code_for(p_secret text, p_window bigint, p_salt integer, p_length integer)
returns text
language plpgsql immutable set search_path = '' as $$
declare
  mac bytea := extensions.hmac(int8send(p_window) || int8send(p_salt::bigint),
                               convert_to(p_secret, 'UTF8'), 'sha256');
  o integer := get_byte(mac, 31) & 15;
  bin bigint := ((get_byte(mac, o) & 127)::bigint << 24)
              | (get_byte(mac, o + 1)::bigint << 16)
              | (get_byte(mac, o + 2)::bigint << 8)
              |  get_byte(mac, o + 3)::bigint;
begin
  return lpad((bin % (10::bigint ^ p_length)::bigint)::text, p_length, '0');
end $$;

create or replace function public.start_code_window(p_at timestamptz) returns bigint
language sql stable set search_path = '' as $$
  select floor(extract(epoch from p_at) * 1000
               / (public.setting_int('start_code_rotate_minutes') * 60000))::bigint
$$;

-- True if the code is right at that time (or in the grace windows), with
-- any "New code" press up to the limit.
create or replace function public.start_code_ok(p_secret text, p_code text, p_at timestamptz)
returns boolean
language plpgsql stable set search_path = '' as $$
declare
  w bigint := public.start_code_window(p_at);
  len integer := public.setting_int('start_code_length');
  grace integer := public.setting_int('start_code_grace_windows');
  max_new integer := public.setting_int('start_code_max_new');
begin
  for back in 0..grace loop
    for s in 0..max_new loop
      if public.start_code_for(p_secret, w - back, s, len) = p_code then
        return true;
      end if;
    end loop;
  end loop;
  return false;
end $$;

-- ---------------------------------------------------------------------
-- Strikes and blocks
-- ---------------------------------------------------------------------
create or replace function public._refresh_strikes(p_user uuid) returns integer
language plpgsql set search_path = '' as $$
declare n integer;
begin
  select count(*) into n from public.strikes where user_id = p_user and cleared_at is null;
  update public.profiles set strikes = n where id = p_user;
  return n;
end $$;

-- Give one strike; block the account when the limit is reached.
create or replace function public._give_strike(p_user uuid, p_reason text, p_job uuid)
returns void
language plpgsql set search_path = '' as $$
declare n integer;
begin
  insert into public.strikes (user_id, reason, job_id) values (p_user, p_reason, p_job);
  if p_reason = 'no_show' then
    update public.profiles set no_shows = no_shows + 1 where id = p_user;
  end if;
  n := public._refresh_strikes(p_user);
  if n >= public.setting_int('strikes_to_block') then
    update public.profiles
       set blocked_until = greatest(coalesce(blocked_until, now()), now())
                           + make_interval(days => public.setting_int('block_days'))
     where id = p_user;
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Posting and changing work (screen 5)
-- ---------------------------------------------------------------------
create or replace function public.post_job(
  p_work_type_id text, p_workers_needed integer, p_starts_at timestamptz,
  p_rate integer, p_place_id uuid, p_transport boolean default false)
returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  v_id uuid;
begin
  perform public._require_not_blocked(me);
  if not exists (select 1 from public.places where id = p_place_id and owner_id = me) then
    raise exception 'not your farm' using errcode = 'KM009';
  end if;
  if not exists (select 1 from public.work_types where id = p_work_type_id and active) then
    raise exception 'unknown work type' using errcode = 'KM003';
  end if;
  if p_workers_needed is null
     or p_workers_needed < public.setting_int('workers_min')
     or p_workers_needed > public.setting_int('workers_max') then
    raise exception 'workers must be % to %', public.setting_int('workers_min'),
      public.setting_int('workers_max') using errcode = 'KM003';
  end if;
  if p_rate is null or p_rate < public.setting_int('post_rate_min') then
    raise exception 'rate below %', public.setting_int('post_rate_min') using errcode = 'KM003';
  end if;
  if p_starts_at is null or p_starts_at <= now() then
    raise exception 'start time must be in the future' using errcode = 'KM010';
  end if;
  insert into public.jobs (employer_id, work_type_id, workers_needed, starts_at, rate, place_id,
                           transport_provided)
  values (me, p_work_type_id, p_workers_needed, p_starts_at, p_rate, p_place_id,
          coalesce(p_transport, false))
  returning id into v_id;
  update public.profiles set roles = array_append(roles, 'farmer')
   where id = me and not ('farmer' = any (roles));
  return v_id;
end $$;

-- Change the daily rate. If it goes down, accepted workers are asked again
-- (setting rate_lowered_reask) and have reconfirm_hours to answer.
create or replace function public.change_job_rate(p_job uuid, p_rate integer) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
begin
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status not in ('open', 'filled') then
    raise exception 'job already %', j.status using errcode = 'KM004';
  end if;
  if p_rate is null or p_rate < public.setting_int('post_rate_min') then
    raise exception 'rate below %', public.setting_int('post_rate_min') using errcode = 'KM003';
  end if;
  update public.jobs set rate = p_rate where id = p_job;
  if p_rate < j.rate and public.setting_bool('rate_lowered_reask') then
    update public.job_responses
       set needs_reconfirm = true,
           reconfirm_by = now() + make_interval(hours => public.setting_int('reconfirm_hours'))
     where job_id = p_job and status = 'accepted';
  elsif p_rate >= j.rate then
    update public.job_responses set agreed_rate = p_rate
     where job_id = p_job and status = 'accepted';
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Worker answers an alert (screen 4)
-- ---------------------------------------------------------------------
-- Returns the start-code secret, so the phone can check the code offline.
create or replace function public.accept_job(p_job uuid) returns text
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  taken integer;
begin
  perform public._require_not_blocked(me);
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.status <> 'open' or j.starts_at <= now() then
    raise exception 'job not open' using errcode = 'KM004';
  end if;
  if j.employer_id = me then
    raise exception 'cannot accept your own job' using errcode = 'KM009';
  end if;
  if exists (select 1 from public.job_responses
             where job_id = p_job and worker_id = me and status = 'accepted') then
    return j.start_code_secret;  -- pressed twice: fine
  end if;
  select count(*) into taken from public.job_responses
   where job_id = p_job and status = 'accepted';
  if taken >= j.workers_needed then
    raise exception 'job full' using errcode = 'KM004';
  end if;
  insert into public.job_responses (job_id, worker_id, status, agreed_rate)
  values (p_job, me, 'accepted', j.rate)
  on conflict (job_id, worker_id) do update
    set status = 'accepted', agreed_rate = excluded.agreed_rate, responded_at = now(),
        needs_reconfirm = false, reconfirm_by = null;
  if taken + 1 >= j.workers_needed then
    update public.jobs set status = 'filled' where id = p_job;
  end if;
  update public.profiles set roles = array_append(roles, 'worker')
   where id = me and not ('worker' = any (roles));
  return j.start_code_secret;
end $$;

create or replace function public.decline_job(p_job uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := public._me();
begin
  if not exists (select 1 from public.jobs where id = p_job and status = 'open') then
    raise exception 'job not open' using errcode = 'KM004';
  end if;
  insert into public.job_responses (job_id, worker_id, status)
  values (p_job, me, 'declined')
  on conflict (job_id, worker_id) do nothing;
end $$;

-- Worker says yes to a lowered rate.
create or replace function public.reconfirm_job(p_job uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := public._me();
begin
  update public.job_responses r
     set needs_reconfirm = false, reconfirm_by = null, agreed_rate = j.rate
    from public.jobs j
   where r.job_id = p_job and j.id = r.job_id and r.worker_id = me
     and r.status = 'accepted' and r.needs_reconfirm;
  if not found then
    raise exception 'nothing to confirm' using errcode = 'KM004';
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Cancelling (screen 9)
-- ---------------------------------------------------------------------
-- Worker cancels an accepted job. Late cancel = strike(s) from settings,
-- except when the farmer lowered the rate (re-ask), which is always free.
create or replace function public.cancel_my_place(p_job uuid, p_reason text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  r public.job_responses;
  hours numeric;
  strikes_for_late integer := public.setting_int('late_cancel_strikes');
  late boolean;
  given boolean := false;
begin
  select * into j from public.jobs where id = p_job for update;
  select * into r from public.job_responses where job_id = p_job and worker_id = me;
  if j.id is null or r.status is distinct from 'accepted' then
    raise exception 'not accepted' using errcode = 'KM009';
  end if;
  if j.status in ('finished', 'cancelled') then
    raise exception 'job already %', j.status using errcode = 'KM004';
  end if;
  hours := round(extract(epoch from (j.starts_at - now())) / 3600.0, 2);
  late := hours < public.setting_int('free_cancel_hours') and not r.needs_reconfirm;
  update public.job_responses set status = 'cancelled', responded_at = now()
   where job_id = p_job and worker_id = me;
  if j.status = 'filled' then
    update public.jobs set status = 'open' where id = p_job;
  end if;
  if late and strikes_for_late > 0 then
    for i in 1..strikes_for_late loop
      perform public._give_strike(me, 'late_cancel', p_job);
    end loop;
    given := true;
  end if;
  insert into public.cancellations (job_id, user_id, side, reason, hours_before_start, strike_given)
  values (p_job, me, 'worker', coalesce(p_reason, ''), hours, given);
  return jsonb_build_object('strike_given', given,
    'strikes', (select strikes from public.profiles where id = me),
    'blocked_until', (select blocked_until from public.profiles where id = me));
end $$;

-- Farmer cancels the whole job. Strikes only if farmer_late_cancel_strikes > 0.
create or replace function public.cancel_job(p_job uuid, p_reason text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  hours numeric;
  strikes_for_late integer := public.setting_int('farmer_late_cancel_strikes');
  had_workers boolean;
  given boolean := false;
begin
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status in ('started', 'finished', 'cancelled') then
    raise exception 'job already %', j.status using errcode = 'KM004';
  end if;
  hours := round(extract(epoch from (j.starts_at - now())) / 3600.0, 2);
  had_workers := exists (select 1 from public.job_responses where job_id = p_job and status = 'accepted');
  update public.jobs set status = 'cancelled', cancelled_at = now() where id = p_job;
  if had_workers and hours < public.setting_int('free_cancel_hours') and strikes_for_late > 0 then
    for i in 1..strikes_for_late loop
      perform public._give_strike(me, 'late_cancel', p_job);
    end loop;
    given := true;
  end if;
  insert into public.cancellations (job_id, user_id, side, reason, hours_before_start, strike_given)
  values (p_job, me, 'farmer', coalesce(p_reason, ''), hours, given);
  return jsonb_build_object('strike_given', given,
    'workers_to_tell', (select count(*) from public.job_responses
                        where job_id = p_job and status = 'accepted'));
end $$;

-- ---------------------------------------------------------------------
-- Starting work and check-in (screens 20 and 21)
-- ---------------------------------------------------------------------
-- The farmer starts work standing in the farm: the phone's GPS becomes the
-- farm pin that check-ins are measured from (when it is accurate enough).
create or replace function public.start_work(
  p_job uuid, p_lat double precision default null, p_lng double precision default null,
  p_accuracy_m integer default null)
returns text
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
begin
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status in ('finished', 'cancelled') then
    raise exception 'job already %', j.status using errcode = 'KM004';
  end if;
  if now() < j.starts_at - make_interval(mins => public.setting_int('checkin_early_minutes')) then
    raise exception 'too early' using errcode = 'KM010';
  end if;
  if p_lat is not null and p_lng is not null
     and coalesce(p_accuracy_m, 0) <= public.setting_int('checkin_max_accuracy_m') then
    update public.places
       set location = extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography
     where id = j.place_id;
  end if;
  if j.status <> 'started' then
    update public.jobs set status = 'started', started_at = now() where id = p_job;
  end if;
  return j.start_code_secret;
end $$;

-- Worker check-in. Works for offline check-ins too: p_device_time is when
-- the phone recorded it, and the code is checked for that time.
-- Answers {ok, result}; result is one of:
--   checked_in, already_in, not_accepted, job_closed, too_early, too_late,
--   sync_too_late, fake_gps, weak_gps, too_far, wrong_code, locked
create or replace function public.check_in(
  p_job uuid, p_code text, p_lat double precision, p_lng double precision,
  p_accuracy_m integer, p_mock boolean, p_device_time timestamptz default null)
returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  pl public.places;
  at_time timestamptz := coalesce(p_device_time, now());
  here extensions.geography;
  dist integer;
  radius integer;
  wrong integer;
  v_code_ok boolean;
  outcome text;
  existing public.attendance;
begin
  select * into j from public.jobs where id = p_job;
  select * into existing from public.attendance where job_id = p_job and worker_id = me;
  if existing.check_in_at is not null then
    return jsonb_build_object('ok', true, 'result', 'already_in', 'at', existing.check_in_at);
  end if;
  if j.id is null or not exists (select 1 from public.job_responses
       where job_id = p_job and worker_id = me and status = 'accepted') then
    return jsonb_build_object('ok', false, 'result', 'not_accepted');
  end if;
  select * into pl from public.places where id = j.place_id;
  if p_lat is not null and p_lng is not null then
    here := extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography;
    dist := round(extensions.st_distance(here, pl.location))::integer;
  end if;
  radius := coalesce(pl.geofence_m, public.setting_int('checkin_radius_m'));
  select count(*) into wrong from public.checkin_attempts
   where job_id = p_job and worker_id = me and code_ok = false;

  -- Order matters: the cheapest, clearest reason first.
  if j.status in ('finished', 'cancelled') then
    outcome := 'job_closed';
  elsif wrong >= public.setting_int('checkin_max_wrong_tries') then
    outcome := 'locked';
  elsif p_device_time is not null and p_device_time > now() + interval '5 minutes' then
    outcome := 'too_early';  -- phone clock ahead
  elsif at_time < now() - make_interval(hours => public.setting_int('offline_sync_max_hours')) then
    outcome := 'sync_too_late';
  elsif at_time < j.starts_at - make_interval(mins => public.setting_int('checkin_early_minutes')) then
    outcome := 'too_early';
  elsif at_time > j.starts_at + make_interval(mins => public.setting_int('noshow_after_minutes')) then
    outcome := 'too_late';
  elsif coalesce(p_mock, false) and public.setting_bool('block_mock_location') then
    outcome := 'fake_gps';
  elsif here is null or coalesce(p_accuracy_m, 0) > public.setting_int('checkin_max_accuracy_m') then
    outcome := 'weak_gps';
  elsif dist > radius then
    outcome := 'too_far';
  else
    v_code_ok := public.start_code_ok(j.start_code_secret, coalesce(p_code, ''), at_time);
    outcome := case when v_code_ok then 'checked_in' else 'wrong_code' end;
  end if;

  insert into public.checkin_attempts (job_id, worker_id, device_time, location, accuracy_m,
    distance_m, mock_location, code_ok, result)
  values (p_job, me, p_device_time, here, p_accuracy_m, dist, coalesce(p_mock, false), v_code_ok, outcome);

  if outcome <> 'checked_in' then
    return jsonb_build_object('ok', false, 'result', outcome, 'distance_m', dist, 'radius_m', radius,
      'tries_left', greatest(public.setting_int('checkin_max_wrong_tries') - wrong
                             - case when outcome = 'wrong_code' then 1 else 0 end, 0));
  end if;

  insert into public.attendance (job_id, worker_id, method, check_in_at, check_in_location,
    check_in_accuracy_m, mock_location_flag, device_time)
  values (p_job, me, 'code', at_time, here, p_accuracy_m, coalesce(p_mock, false), p_device_time)
  on conflict (job_id, worker_id) do update
    set method = 'code', check_in_at = excluded.check_in_at, check_in_location = excluded.check_in_location,
        check_in_accuracy_m = excluded.check_in_accuracy_m, mock_location_flag = excluded.mock_location_flag,
        device_time = excluded.device_time, absent = false, synced_at = now();
  return jsonb_build_object('ok', true, 'result', 'checked_in', 'at', at_time, 'distance_m', dist);
end $$;

-- ---------------------------------------------------------------------
-- Attendance list (screen 22): farmer marks workers without a smartphone
-- ---------------------------------------------------------------------
create or replace function public.mark_attendance(p_job uuid, p_worker uuid, p_present boolean)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  a public.attendance;
begin
  select * into j from public.jobs where id = p_job;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status not in ('filled', 'open', 'started') then
    raise exception 'job already %', j.status using errcode = 'KM004';
  end if;
  if not exists (select 1 from public.job_responses
                 where job_id = p_job and worker_id = p_worker and status = 'accepted') then
    raise exception 'not a worker on this job' using errcode = 'KM009';
  end if;
  select * into a from public.attendance where job_id = p_job and worker_id = p_worker;
  if a.method = 'code' and a.check_in_at is not null then
    raise exception 'worker checked in with the code' using errcode = 'KM004';
  end if;
  if a.confirmed_at is not null then
    raise exception 'attendance already confirmed' using errcode = 'KM004';
  end if;
  insert into public.attendance (job_id, worker_id, method, check_in_at, marked_by, absent)
  values (p_job, p_worker, 'manual', case when p_present then now() end, me, not p_present)
  on conflict (job_id, worker_id) do update
    set method = 'manual', check_in_at = case when p_present then coalesce(public.attendance.check_in_at, now()) end,
        marked_by = me, absent = not p_present;
end $$;

create or replace function public.confirm_attendance(p_job uuid) returns integer
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  n integer;
begin
  if not exists (select 1 from public.jobs where id = p_job and employer_id = me) then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  update public.attendance set confirmed_at = now()
   where job_id = p_job and confirmed_at is null;
  select count(*) into n from public.attendance
   where job_id = p_job and check_in_at is not null and not absent;
  return n;
end $$;

-- ---------------------------------------------------------------------
-- End of work (screen 23): receipts
-- ---------------------------------------------------------------------
create or replace function public.finish_work(p_job uuid) returns integer
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  n integer;
begin
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status <> 'started' then
    raise exception 'job is %', j.status using errcode = 'KM004';
  end if;
  update public.jobs set status = 'finished', finished_at = now() where id = p_job;
  update public.attendance set check_out_at = now(), confirmed_at = coalesce(confirmed_at, now())
   where job_id = p_job and check_in_at is not null and not absent;
  insert into public.receipts (job_id, worker_id, start_at, end_at, minutes, amount)
  select a.job_id, a.worker_id, a.check_in_at, greatest(now(), a.check_in_at),
         greatest(0, floor(extract(epoch from (now() - a.check_in_at)) / 60))::integer,
         coalesce(r.agreed_rate, j.rate)
    from public.attendance a
    join public.job_responses r on r.job_id = a.job_id and r.worker_id = a.worker_id
   where a.job_id = p_job and a.check_in_at is not null and not a.absent
  on conflict (job_id, worker_id) do nothing;
  get diagnostics n = row_count;
  update public.profiles p set jobs_done = jobs_done + 1
    from public.receipts rc where rc.job_id = p_job and rc.worker_id = p.id;
  update public.profiles set jobs_done = jobs_done + 1 where id = me;
  return n;
end $$;

-- Worker answers "Is this correct?". Wrong = a dispute the support team sees.
create or replace function public.answer_receipt(p_receipt uuid, p_correct boolean, p_reason text default null)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  rc public.receipts;
begin
  select * into rc from public.receipts where id = p_receipt for update;
  if rc.id is null or rc.worker_id <> me then
    raise exception 'not your receipt' using errcode = 'KM009';
  end if;
  if rc.worker_response is not null then
    raise exception 'already answered' using errcode = 'KM004';
  end if;
  update public.receipts
     set worker_response = case when p_correct then 'correct' else 'wrong' end::public.receipt_answer,
         dispute_reason = case when p_correct then null else coalesce(p_reason, '') end,
         responded_at = now()
   where id = p_receipt;
  if not p_correct then
    insert into public.complaints (user_id, job_id, category, notes)
    values (me, rc.job_id, 'pay', 'Receipt marked wrong: ' || coalesce(p_reason, ''));
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Ratings (screen 18): hidden until both rate or the waiting time passes
-- ---------------------------------------------------------------------
create or replace function public._refresh_rating(p_user uuid) returns void
language sql set search_path = '' as $$
  update public.profiles p
     set rating_count = s.n,
         rating_avg = s.avg
    from (select count(*)::integer as n,
                 round(avg(case face when 'good' then 5 when 'ok' then 3 else 1 end), 2) as avg
            from public.ratings
           where to_user = p_user and revealed_at is not null and revealed_at <= now()) s
   where p.id = p_user
$$;

create or replace function public.rate(p_job uuid, p_to uuid, p_face public.rating_face, p_tags text[] default '{}')
returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  worked boolean;
begin
  select * into j from public.jobs where id = p_job;
  if j.id is null or j.status <> 'finished' then
    raise exception 'job not finished' using errcode = 'KM004';
  end if;
  -- Farmer rates a worker who worked; a worker who worked rates the farmer.
  if me = j.employer_id then
    worked := exists (select 1 from public.receipts where job_id = p_job and worker_id = p_to);
  else
    worked := p_to = j.employer_id
      and exists (select 1 from public.receipts where job_id = p_job and worker_id = me);
  end if;
  if not worked then
    raise exception 'you can only rate people you worked with' using errcode = 'KM009';
  end if;
  if coalesce(array_length(p_tags, 1), 0) > 8
     or exists (select 1 from unnest(p_tags) t where t !~ '^[a-z_]{1,30}$') then
    raise exception 'bad tags' using errcode = 'KM003';
  end if;
  insert into public.ratings (job_id, from_user, to_user, face, tags)
  values (p_job, me, p_to, p_face, coalesce(p_tags, '{}'))
  on conflict (job_id, from_user, to_user) do nothing;
  if not found then
    raise exception 'already rated' using errcode = 'KM004';
  end if;
  -- Both sides have rated: show both now.
  if exists (select 1 from public.ratings where job_id = p_job and from_user = p_to and to_user = me) then
    update public.ratings set revealed_at = now()
     where job_id = p_job and revealed_at is null
       and ((from_user = me and to_user = p_to) or (from_user = p_to and to_user = me));
    perform public._refresh_rating(me);
    perform public._refresh_rating(p_to);
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Job alerts (screen 4): open work near me, of the kinds I chose
-- ---------------------------------------------------------------------
create or replace function public.jobs_near_me() returns table (
  job_id uuid, work_type_id text, workers_needed integer, workers_taken integer,
  starts_at timestamptz, rate integer, village_id text, distance_m integer,
  employer_id uuid, employer_name text, employer_rating numeric, transport_provided boolean)
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := public._me();
  home extensions.geography;
begin
  select coalesce(p.home_location, v.location) into home
    from public.profiles p left join public.villages v on v.id = p.village_id
   where p.id = me;
  return query
  select j.id, j.work_type_id, j.workers_needed,
         (select count(*)::integer from public.job_responses r where r.job_id = j.id and r.status = 'accepted'),
         j.starts_at, j.rate, pl.village_id,
         case when home is null then null
              else round(extensions.st_distance(home, pl.location))::integer end,
         e.id, e.name, e.rating_avg, j.transport_provided
    from public.jobs j
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
   where j.status = 'open' and j.starts_at > now() and j.employer_id <> me
     and (not exists (select 1 from public.worker_work_types w where w.user_id = me)
          or j.work_type_id in (select w.work_type_id from public.worker_work_types w where w.user_id = me))
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me and r.status in ('declined', 'cancelled'))
     and (home is null
          or extensions.st_dwithin(home, pl.location, public.setting_int('alert_radius_km') * 1000))
   order by j.starts_at, 8 nulls last;
end $$;

-- ---------------------------------------------------------------------
-- Automatic jobs (run every few minutes by the scheduler)
-- ---------------------------------------------------------------------
create or replace function public.run_maintenance() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  rec record;
  n_noshow integer := 0;
  n_receipts integer;
  n_ratings integer := 0;
  n_forgiven integer := 0;
  n_unblocked integer := 0;
  n_unconfirmed integer := 0;
begin
  -- 1. No check-in N minutes after the start = no-show (one strike).
  for rec in
    select r.job_id, r.worker_id
      from public.job_responses r
      join public.jobs j on j.id = r.job_id
      left join public.attendance a on a.job_id = r.job_id and a.worker_id = r.worker_id
     where r.status = 'accepted' and j.status not in ('cancelled')
       and j.starts_at + make_interval(mins => public.setting_int('noshow_after_minutes')) < now()
       and (a.id is null or (a.check_in_at is null and not a.absent))
  loop
    insert into public.attendance (job_id, worker_id, method, absent)
    values (rec.job_id, rec.worker_id, 'manual', true)
    on conflict (job_id, worker_id) do update set absent = true;
    perform public._give_strike(rec.worker_id, 'no_show', rec.job_id);
    n_noshow := n_noshow + 1;
  end loop;
  -- A worker marked absent by the farmer also gets the no-show strike once.
  for rec in
    select a.job_id, a.worker_id from public.attendance a join public.jobs j on j.id = a.job_id
     where a.absent and j.starts_at + make_interval(mins => public.setting_int('noshow_after_minutes')) < now()
       and not exists (select 1 from public.strikes s where s.user_id = a.worker_id
                       and s.job_id = a.job_id and s.reason = 'no_show')
  loop
    perform public._give_strike(rec.worker_id, 'no_show', rec.job_id);
    n_noshow := n_noshow + 1;
  end loop;

  -- 2. Receipts with no answer after N hours count as correct.
  update public.receipts set worker_response = 'auto', responded_at = now()
   where worker_response is null
     and created_at < now() - make_interval(hours => public.setting_int('receipt_auto_accept_hours'));
  get diagnostics n_receipts = row_count;

  -- 3. Ratings are shown after N hours even if the other side did not rate.
  for rec in
    update public.ratings set revealed_at = now()
     where revealed_at is null
       and created_at < now() - make_interval(hours => public.setting_int('rating_reveal_hours'))
    returning to_user
  loop
    perform public._refresh_rating(rec.to_user);
    n_ratings := n_ratings + 1;
  end loop;

  -- 4. Blocks that have ended: the strikes that caused them are cleared.
  for rec in
    update public.profiles set blocked_until = null
     where blocked_until is not null and blocked_until <= now()
    returning id
  loop
    update public.strikes set cleared_at = now(), clear_note = 'block served'
     where user_id = rec.id and cleared_at is null;
    perform public._refresh_strikes(rec.id);
    n_unblocked := n_unblocked + 1;
  end loop;

  -- 5. N days without a new strike clears the oldest one (then N more days
  --    for the next one).
  for rec in
    select s.user_id, min(s.id) as oldest
      from public.strikes s
     where s.cleared_at is null
     group by s.user_id
    having greatest(max(s.created_at),
                    coalesce((select max(c.cleared_at) from public.strikes c
                              where c.user_id = s.user_id and c.clear_note = 'forgiven'), '-infinity'))
           < now() - make_interval(days => public.setting_int('strike_forgive_days'))
  loop
    update public.strikes set cleared_at = now(), clear_note = 'forgiven' where id = rec.oldest;
    perform public._refresh_strikes(rec.user_id);
    n_forgiven := n_forgiven + 1;
  end loop;

  -- 6. Workers who did not re-confirm a lowered rate in time are released
  --    (no strike) and the place opens again.
  for rec in
    update public.job_responses set status = 'cancelled', needs_reconfirm = false
     where needs_reconfirm and reconfirm_by < now() and status = 'accepted'
    returning job_id
  loop
    update public.jobs set status = 'open' where id = rec.job_id and status = 'filled';
    n_unconfirmed := n_unconfirmed + 1;
  end loop;

  return jsonb_build_object('no_shows', n_noshow, 'receipts_auto_accepted', n_receipts,
    'ratings_revealed', n_ratings, 'unblocked', n_unblocked, 'strikes_forgiven', n_forgiven,
    'released_unconfirmed', n_unconfirmed);
end $$;

-- Run the automatic jobs every 5 minutes where the scheduler (pg_cron) is
-- available (it is on Supabase; plain test databases skip this).
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    begin
      create extension if not exists pg_cron;
      perform cron.schedule('kaam-mitra-maintenance', '*/5 * * * *', 'select public.run_maintenance()');
    exception when others then
      raise notice 'scheduler not set up here: %', sqlerrm;
    end;
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Who may call what
-- ---------------------------------------------------------------------
revoke execute on all functions in schema public from public, anon;
grant execute on function public.is_admin() to anon;

grant execute on function
  public.post_job(text, integer, timestamptz, integer, uuid, boolean),
  public.change_job_rate(uuid, integer),
  public.accept_job(uuid),
  public.decline_job(uuid),
  public.reconfirm_job(uuid),
  public.cancel_my_place(uuid, text),
  public.cancel_job(uuid, text),
  public.start_work(uuid, double precision, double precision, integer),
  public.check_in(uuid, text, double precision, double precision, integer, boolean, timestamptz),
  public.mark_attendance(uuid, uuid, boolean),
  public.confirm_attendance(uuid),
  public.finish_work(uuid),
  public.answer_receipt(uuid, boolean, text),
  public.rate(uuid, uuid, public.rating_face, text[]),
  public.jobs_near_me()
to authenticated;

-- Inside helpers: not callable from the app.
revoke execute on function public._me(), public._require_not_blocked(uuid),
  public._refresh_strikes(uuid), public._give_strike(uuid, text, uuid),
  public._refresh_rating(uuid), public.run_maintenance(),
  public.start_code_for(text, bigint, integer, integer), public.start_code_window(timestamptz),
  public.start_code_ok(text, text, timestamptz)
from authenticated;

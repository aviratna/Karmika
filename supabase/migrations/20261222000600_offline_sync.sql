-- Kaam Mitra · step 7: work-day actions made without internet.
--
-- The phone keeps check-ins (worker) and start / attendance / finish
-- (farmer) when there is no signal and sends them later, with the time the
-- phone recorded. The server accepts that time when it is not in the future
-- and at most offline_sync_max_hours old (setting).

create function public._offline_time(p timestamptz) returns timestamptz
language plpgsql stable set search_path = '' as $$
begin
  if p is null or p > now() then
    return now();  -- online, or the phone clock is ahead
  end if;
  if p < now() - make_interval(hours => public.setting_int('offline_sync_max_hours')) then
    raise exception 'sync too late' using errcode = 'KM010';
  end if;
  return p;
end $$;

-- ---------------------------------------------------------------------
-- Check-in: also accepted after the farmer finished, when the phone
-- recorded it before the finish (the worker's phone had no signal).
-- ---------------------------------------------------------------------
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
  if j.status = 'cancelled'
     or (j.status = 'finished' and (p_device_time is null or at_time > j.finished_at)) then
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
  -- The farmer already finished (their phone was online first): the
  -- worker's receipt is made now, for the time between the two.
  if j.status = 'finished' then
    insert into public.receipts (job_id, worker_id, start_at, end_at, minutes, amount)
    select p_job, me, at_time, j.finished_at,
           greatest(0, floor(extract(epoch from (j.finished_at - at_time)) / 60))::integer,
           coalesce(r.agreed_rate, j.rate)
      from public.job_responses r
     where r.job_id = p_job and r.worker_id = me and r.status = 'accepted'
    on conflict (job_id, worker_id) do nothing;
    if found then
      update public.attendance set check_out_at = j.finished_at, confirmed_at = coalesce(confirmed_at, now())
       where job_id = p_job and worker_id = me;
      update public.profiles set jobs_done = jobs_done + 1 where id = me;
    end if;
  end if;
  return jsonb_build_object('ok', true, 'result', 'checked_in', 'at', at_time, 'distance_m', dist);
end $$;

-- ---------------------------------------------------------------------
-- Start work, with the time the farmer's phone pressed it.
-- ---------------------------------------------------------------------
drop function public.start_work(uuid, double precision, double precision, integer);
create function public.start_work(
  p_job uuid, p_lat double precision default null, p_lng double precision default null,
  p_accuracy_m integer default null, p_device_time timestamptz default null)
returns text
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  at_time timestamptz := public._offline_time(p_device_time);
begin
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status in ('finished', 'cancelled') then
    raise exception 'job already %', j.status using errcode = 'KM004';
  end if;
  if at_time < j.starts_at - make_interval(mins => public.setting_int('checkin_early_minutes')) then
    raise exception 'too early' using errcode = 'KM010';
  end if;
  if p_lat is not null and p_lng is not null
     and coalesce(p_accuracy_m, 0) <= public.setting_int('checkin_max_accuracy_m') then
    update public.places
       set location = extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography
     where id = j.place_id;
  end if;
  if j.status <> 'started' then
    update public.jobs set status = 'started', started_at = at_time where id = p_job;
  end if;
  return j.start_code_secret;
end $$;

-- ---------------------------------------------------------------------
-- Farmer marks a worker present or absent, with the phone's time.
-- ---------------------------------------------------------------------
drop function public.mark_attendance(uuid, uuid, boolean);
create function public.mark_attendance(p_job uuid, p_worker uuid, p_present boolean,
  p_device_time timestamptz default null)
returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  a public.attendance;
  at_time timestamptz := public._offline_time(p_device_time);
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
  insert into public.attendance (job_id, worker_id, method, check_in_at, marked_by, absent, device_time)
  values (p_job, p_worker, 'manual', case when p_present then at_time end, me, not p_present, p_device_time)
  on conflict (job_id, worker_id) do update
    set method = 'manual', check_in_at = case when p_present then coalesce(public.attendance.check_in_at, at_time) end,
        marked_by = me, absent = not p_present, device_time = excluded.device_time, synced_at = now();
end $$;

-- ---------------------------------------------------------------------
-- Finish work, with the time the farmer's phone pressed it: hours on the
-- receipts run until then.
-- ---------------------------------------------------------------------
drop function public.finish_work(uuid);
create function public.finish_work(p_job uuid, p_device_time timestamptz default null) returns integer
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  n integer;
  at_time timestamptz := public._offline_time(p_device_time);
begin
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status <> 'started' then
    raise exception 'job is %', j.status using errcode = 'KM004';
  end if;
  at_time := greatest(at_time, j.started_at);
  update public.jobs set status = 'finished', finished_at = at_time where id = p_job;
  update public.attendance set check_out_at = greatest(at_time, check_in_at), confirmed_at = coalesce(confirmed_at, now())
   where job_id = p_job and check_in_at is not null and not absent;
  insert into public.receipts (job_id, worker_id, start_at, end_at, minutes, amount)
  select a.job_id, a.worker_id, a.check_in_at, greatest(at_time, a.check_in_at),
         greatest(0, floor(extract(epoch from (at_time - a.check_in_at)) / 60))::integer,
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

-- Lock: only signed-in people, only through these functions.
revoke execute on function public._offline_time(timestamptz) from public, anon, authenticated;
revoke execute on function public.check_in(uuid, text, double precision, double precision, integer, boolean, timestamptz) from public, anon;
revoke execute on function public.start_work(uuid, double precision, double precision, integer, timestamptz) from public, anon;
revoke execute on function public.mark_attendance(uuid, uuid, boolean, timestamptz) from public, anon;
revoke execute on function public.finish_work(uuid, timestamptz) from public, anon;
grant execute on function public.check_in(uuid, text, double precision, double precision, integer, boolean, timestamptz) to authenticated;
grant execute on function public.start_work(uuid, double precision, double precision, integer, timestamptz) to authenticated;
grant execute on function public.mark_attendance(uuid, uuid, boolean, timestamptz) to authenticated;
grant execute on function public.finish_work(uuid, timestamptz) to authenticated;

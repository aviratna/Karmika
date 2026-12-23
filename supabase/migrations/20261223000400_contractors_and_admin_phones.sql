-- Kaam Mitra · contractors (मुकादम / ठेकेदार) bring a group of workers,
-- and admin phone numbers kept out of git.
--
-- A contractor accepts a job for several places at once ("I will bring 8
-- people"). That is one response with group_size = 8: the farmer sees one
-- name with 8 places taken. The contractor checks the group in with the
-- start code and says how many came (attendance.people); the receipt is
-- for all of them (receipts.people, amount = rate x people).
--
-- Every "how many workers are coming" now adds up group sizes.

alter table public.job_responses
  add column group_size integer not null default 1 check (group_size between 1 and 100);
alter table public.attendance
  add column people integer not null default 1 check (people between 0 and 100);
alter table public.receipts
  add column people integer not null default 1 check (people between 0 and 100);

-- Places taken on a job (a contractor's group counts as its size).
create function public._taken(p_job uuid) returns integer
language sql stable security definer set search_path = '' as $$
  select coalesce(sum(r.group_size), 0)::integer from public.job_responses r
   where r.job_id = p_job and r.status = 'accepted'
$$;

-- Accept for yourself (1) or for your group (contractor).
drop function public.accept_job(uuid);
create function public.accept_job(p_job uuid, p_count integer default 1) returns text
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  taken integer;
begin
  perform public._require_not_blocked(me);
  if p_count is null or p_count < 1 or p_count > public.setting_int('workers_max') then
    raise exception 'group size must be 1 to %', public.setting_int('workers_max') using errcode = 'KM003';
  end if;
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
  taken := public._taken(p_job);
  if taken + p_count > j.workers_needed then
    raise exception 'job full' using errcode = 'KM004';
  end if;
  insert into public.job_responses (job_id, worker_id, status, agreed_rate, group_size)
  values (p_job, me, 'accepted', j.rate, p_count)
  on conflict (job_id, worker_id) do update
    set status = 'accepted', agreed_rate = excluded.agreed_rate, responded_at = now(),
        needs_reconfirm = false, reconfirm_by = null, group_size = excluded.group_size;
  if taken + p_count >= j.workers_needed then
    update public.jobs set status = 'filled' where id = p_job;
  end if;
  update public.profiles set roles = array_append(roles, 'worker')
   where id = me and not ('worker' = any (roles));
  return j.start_code_secret;
end $$;

create or replace function public.jobs_near_me() returns table (
  job_id uuid, work_type_id text, workers_needed integer, workers_taken integer,
  starts_at timestamptz, rate integer, village_id text, distance_m integer,
  employer_id uuid, employer_name text, employer_rating numeric, transport_provided boolean,
  work_title text, description text)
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
         public._taken(j.id),
         j.starts_at, j.rate, pl.village_id,
         case when home is null then null
              else round(extensions.st_distance(home, pl.location))::integer end,
         e.id, e.name, e.rating_avg, j.transport_provided, j.work_title, j.description
    from public.jobs j
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
   where j.status = 'open' and j.starts_at > now() and j.employer_id <> me
     and (not exists (select 1 from public.worker_work_types w where w.user_id = me)
          or j.work_type_id in (select w.work_type_id from public.worker_work_types w where w.user_id = me))
     -- said "No", or already coming
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me and r.status in ('declined', 'accepted'))
     -- cancelled late (with a strike): stays hidden
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me and r.status = 'cancelled'
                       and exists (select 1 from public.cancellations c
                                   where c.job_id = j.id and c.user_id = me and c.strike_given))
     and (home is null
          or extensions.st_dwithin(home, pl.location, public.setting_int('alert_radius_km') * 1000))
   order by j.starts_at, 8 nulls last;
end $$;

create or replace function public.farmer_my_jobs() returns table (
  job_id uuid, work_type_id text, work_title text, workers_needed integer, accepted integer,
  starts_at timestamptz, rate integer, status public.job_status, village_id text)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.work_title, j.workers_needed,
         public._taken(j.id),
         j.starts_at, j.rate, j.status, pl.village_id
    from public.jobs j
    join public.places pl on pl.id = j.place_id
   where j.employer_id = auth.uid()
     and (j.status in ('open', 'filled', 'started') or j.starts_at > now() - interval '30 days')
   order by (j.status in ('open', 'filled', 'started')) desc,
            case when j.status in ('open', 'filled', 'started') then j.starts_at end,
            j.starts_at desc
   limit 50
$$;

drop function public.worker_current_job(uuid);
create function public.worker_current_job(p_job uuid default null) returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, farmer_id uuid, farmer_name text,
  farmer_rating numeric, farmer_phone text, place_lat double precision, place_lng double precision,
  radius_m integer, checked_in_at timestamptz, needs_reconfirm boolean,
  receipt_id uuid, receipt_answer public.receipt_answer, rated_farmer boolean,
  work_title text, description text, group_size integer)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, r.agreed_rate, pl.village_id, j.status,
         e.id, e.name, e.rating_avg, e.phone,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m')),
         a.check_in_at, r.needs_reconfirm, rc.id, rc.worker_response,
         exists (select 1 from public.ratings rt
                 where rt.job_id = j.id and rt.from_user = auth.uid() and rt.to_user = e.id),
         j.work_title, j.description, r.group_size
    from public.job_responses r
    join public.jobs j on j.id = r.job_id
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
    left join public.attendance a on a.job_id = j.id and a.worker_id = r.worker_id
    left join public.receipts rc on rc.job_id = j.id and rc.worker_id = r.worker_id
   where r.worker_id = auth.uid() and r.status = 'accepted' and j.status <> 'cancelled'
     and (p_job is null or j.id = p_job)
     and (p_job is not null or j.status <> 'finished'
          or (rc.id is not null and j.finished_at > now() - interval '2 days'
              and (rc.worker_response is null
                   or not exists (select 1 from public.ratings rt
                                  where rt.job_id = j.id and rt.from_user = auth.uid()))))
   order by (j.status = 'finished'), j.starts_at
   limit 1
$$;

drop function public.worker_my_jobs();
create function public.worker_my_jobs() returns table (
  job_id uuid, work_type_id text, work_title text, starts_at timestamptz, rate integer,
  status public.job_status, village_id text, farmer_name text, checked_in boolean,
  receipt_answer public.receipt_answer, group_size integer)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.work_title, j.starts_at, coalesce(r.agreed_rate, j.rate), j.status,
         pl.village_id, e.name, a.check_in_at is not null, rc.worker_response, r.group_size
    from public.job_responses r
    join public.jobs j on j.id = r.job_id
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
    left join public.attendance a on a.job_id = j.id and a.worker_id = r.worker_id
    left join public.receipts rc on rc.job_id = j.id and rc.worker_id = r.worker_id
   where r.worker_id = auth.uid() and r.status = 'accepted'
     and (j.status in ('open', 'filled', 'started') or j.starts_at > now() - interval '30 days')
   order by (j.status in ('open', 'filled', 'started')) desc,
            case when j.status in ('open', 'filled', 'started') then j.starts_at end,
            j.starts_at desc
   limit 50
$$;

drop function public.check_in(uuid, text, double precision, double precision, integer, boolean, timestamptz);
create function public.check_in(
  p_job uuid, p_code text, p_lat double precision, p_lng double precision,
  p_accuracy_m integer, p_mock boolean, p_device_time timestamptz default null,
  p_people integer default null)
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
  grp integer;
  came integer;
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
  -- A contractor says how many of the group came (at most the group size).
  select r.group_size into grp from public.job_responses r where r.job_id = p_job and r.worker_id = me;
  came := least(greatest(coalesce(p_people, grp), 1), grp);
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
    check_in_accuracy_m, mock_location_flag, device_time, people)
  values (p_job, me, 'code', at_time, here, p_accuracy_m, coalesce(p_mock, false), p_device_time, came)
  on conflict (job_id, worker_id) do update
    set method = 'code', check_in_at = excluded.check_in_at, check_in_location = excluded.check_in_location,
        check_in_accuracy_m = excluded.check_in_accuracy_m, mock_location_flag = excluded.mock_location_flag,
        device_time = excluded.device_time, absent = false, synced_at = now(), people = excluded.people;
  -- The farmer already finished (their phone was online first): the
  -- worker's receipt is made now, for the time between the two.
  if j.status = 'finished' then
    insert into public.receipts (job_id, worker_id, start_at, end_at, minutes, amount, people)
    select p_job, me, at_time, j.finished_at,
           greatest(0, floor(extract(epoch from (j.finished_at - at_time)) / 60))::integer,
           coalesce(r.agreed_rate, j.rate) * came, came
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

create or replace function public.mark_attendance(p_job uuid, p_worker uuid, p_present boolean,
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
  insert into public.attendance (job_id, worker_id, method, check_in_at, marked_by, absent, device_time, people)
  values (p_job, p_worker, 'manual', case when p_present then at_time end, me, not p_present, p_device_time,
          case when p_present then (select group_size from public.job_responses
                                    where job_id = p_job and worker_id = p_worker) else 0 end)
  on conflict (job_id, worker_id) do update
    set method = 'manual', check_in_at = case when p_present then coalesce(public.attendance.check_in_at, at_time) end,
        marked_by = me, absent = not p_present, device_time = excluded.device_time, synced_at = now(),
        people = excluded.people;
end $$;

create or replace function public.finish_work(p_job uuid, p_device_time timestamptz default null) returns integer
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
  insert into public.receipts (job_id, worker_id, start_at, end_at, minutes, amount, people)
  select a.job_id, a.worker_id, a.check_in_at, greatest(at_time, a.check_in_at),
         greatest(0, floor(extract(epoch from (at_time - a.check_in_at)) / 60))::integer,
         coalesce(r.agreed_rate, j.rate) * greatest(a.people, 1), greatest(a.people, 1)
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

drop function public.job_workers(uuid);
create function public.job_workers(p_job uuid) returns table (
  worker_id uuid, name text, rating numeric, jobs_done integer, distance_m integer,
  status public.response_status, bid_amount integer, phone text,
  check_in_at timestamptz, method public.attend_method, absent boolean, confirmed boolean,
  receipt_id uuid, rated boolean, group_size integer, people integer)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.jobs j where j.id = p_job and j.employer_id = auth.uid()) then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  return query
  select r.worker_id, p.name, p.rating_avg, p.jobs_done,
         round(extensions.st_distance(coalesce(p.home_location, v.location), pl.location))::integer,
         r.status, r.bid_amount,
         case when r.status = 'accepted' then p.phone end,
         a.check_in_at, a.method, coalesce(a.absent, false), a.confirmed_at is not null,
         rc.id,
         exists (select 1 from public.ratings rt
                 where rt.job_id = p_job and rt.from_user = auth.uid() and rt.to_user = r.worker_id),
         r.group_size, coalesce(a.people, 0)
    from public.job_responses r
    join public.jobs j on j.id = r.job_id
    join public.places pl on pl.id = j.place_id
    join public.profiles p on p.id = r.worker_id
    left join public.villages v on v.id = p.village_id
    left join public.attendance a on a.job_id = r.job_id and a.worker_id = r.worker_id
    left join public.receipts rc on rc.job_id = r.job_id and rc.worker_id = r.worker_id
   where r.job_id = p_job and r.status in ('accepted', 'bid')
   order by r.responded_at;
end $$;

create or replace function public.admin_dashboard(p_days integer default 30)
returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  d          integer := least(greatest(coalesce(p_days, 30), 1), 365);
  cur_from   timestamptz := now() - make_interval(days => d);
  prev_from  timestamptz := now() - make_interval(days => 2 * d);
  min_w      integer := public.setting_int('admin_attention_min_workers');
  fill_pct   integer := public.setting_int('admin_attention_fill_pct');
  ns_pct     integer := public.setting_int('admin_attention_noshow_pct');
  cmp_n      integer := public.setting_int('admin_attention_complaints');
  grow_pct   integer := public.setting_int('admin_growth_pct');
  result     jsonb;
begin
  if not public.is_admin() then
    raise exception 'admins only' using errcode = '42501';
  end if;

  drop table if exists pg_temp._j, pg_temp._e;

  -- Every job with its area and how many workers accepted it ("filled").
  create temp table _j on commit drop as
  select j.id, j.work_type_id, j.workers_needed, j.rate, j.status, j.created_at, j.finished_at,
         coalesce(nullif(v.district, ''), '?') as district,
         coalesce(nullif(v.taluka, ''), '?') as taluka,
         least(j.workers_needed,
               public._taken(j.id)) as filled
    from public.jobs j
    join public.places pl on pl.id = j.place_id
    left join public.villages v on v.id = pl.village_id
   where j.created_at >= prev_from;

  -- Things that happened on those jobs (no-shows, complaints, disputes).
  create temp table _e on commit drop as
  select 'no_show' as kind, s.created_at as at, s.job_id from public.strikes s
   where s.reason = 'no_show' and s.created_at >= prev_from
  union all
  select 'late_cancel', c.created_at, c.job_id from public.cancellations c
   where c.created_at >= prev_from and c.hours_before_start < public.setting_int('free_cancel_hours')
  union all
  select 'complaint', c.created_at, c.job_id from public.complaints c where c.created_at >= prev_from
  union all
  select 'dispute', r.responded_at, r.job_id from public.receipts r
   where r.worker_response = 'wrong' and r.responded_at >= prev_from;

  with
  totals as (
    select p.name,
      (select count(*) from _j where created_at >= p.f and created_at < p.t) as jobs_posted,
      (select coalesce(sum(workers_needed), 0) from _j
        where created_at >= p.f and created_at < p.t and status <> 'cancelled') as workers_asked,
      (select coalesce(sum(filled), 0) from _j
        where created_at >= p.f and created_at < p.t and status <> 'cancelled') as workers_found,
      (select count(*) from _j where created_at >= p.f and created_at < p.t and status = 'cancelled') as jobs_cancelled,
      (select count(*) from public.jobs where finished_at >= p.f and finished_at < p.t) as jobs_finished,
      (select coalesce(sum(amount), 0) from public.receipts where created_at >= p.f and created_at < p.t) as wages,
      (select count(*) from public.profiles where created_at >= p.f and created_at < p.t
         and 'worker' = any (roles)) as new_workers,
      (select count(*) from public.profiles where created_at >= p.f and created_at < p.t
         and 'farmer' = any (roles)) as new_farmers,
      (select count(*) from _e where kind = 'no_show' and at >= p.f and at < p.t) as no_shows,
      (select count(*) from _e where kind = 'late_cancel' and at >= p.f and at < p.t) as late_cancels,
      (select count(*) from _e where kind = 'complaint' and at >= p.f and at < p.t) as complaints,
      (select count(*) from _e where kind = 'dispute' and at >= p.f and at < p.t) as disputes
    from (values ('current', cur_from, now() + interval '1 second'),
                 ('previous', prev_from, cur_from)) as p(name, f, t)
  ),
  area_jobs as (
    select district, taluka,
           count(*) filter (where created_at >= cur_from) as jobs,
           count(*) filter (where created_at < cur_from) as jobs_before,
           coalesce(sum(workers_needed) filter (where created_at >= cur_from and status <> 'cancelled'), 0) as asked,
           coalesce(sum(filled) filter (where created_at >= cur_from and status <> 'cancelled'), 0) as filled,
           coalesce(avg(rate) filter (where created_at >= cur_from), 0)::integer as avg_rate
      from _j group by district, taluka
  ),
  area_events as (
    select j.district, j.taluka,
           count(*) filter (where e.kind = 'no_show') as no_shows,
           count(*) filter (where e.kind = 'complaint') as complaints,
           count(*) filter (where e.kind = 'dispute') as disputes
      from _e e join _j j on j.id = e.job_id
     where e.at >= cur_from
     group by j.district, j.taluka
  ),
  area_people as (
    select coalesce(nullif(v.district, ''), '?') as district,
           coalesce(nullif(v.taluka, ''), '?') as taluka,
           count(*) filter (where 'worker' = any (p.roles)) as workers,
           count(*) filter (where 'farmer' = any (p.roles)) as farmers
      from public.profiles p left join public.villages v on v.id = p.village_id
     group by 1, 2
  ),
  areas as (
    select coalesce(a.district, pp.district) as district, coalesce(a.taluka, pp.taluka) as taluka,
           coalesce(a.jobs, 0) as jobs, coalesce(a.jobs_before, 0) as jobs_before,
           coalesce(a.asked, 0) as asked, coalesce(a.filled, 0) as filled,
           coalesce(a.avg_rate, 0) as avg_rate,
           coalesce(ev.no_shows, 0) as no_shows, coalesce(ev.complaints, 0) as complaints,
           coalesce(ev.disputes, 0) as disputes,
           coalesce(pp.workers, 0) as workers, coalesce(pp.farmers, 0) as farmers
      from area_jobs a
      full join area_people pp on pp.district = a.district and pp.taluka = a.taluka
      left join area_events ev on ev.district = coalesce(a.district, pp.district)
                              and ev.taluka = coalesce(a.taluka, pp.taluka)
  ),
  areas_flagged as (
    select a.*,
      array_remove(array[
        case when a.asked >= min_w and a.filled * 100 < a.asked * fill_pct then 'few_workers' end,
        case when a.filled > 0 and a.no_shows * 100 > a.filled * ns_pct then 'no_shows' end,
        case when a.complaints + a.disputes >= cmp_n then 'complaints' end,
        case when a.jobs >= 5 and a.jobs * 100 >= a.jobs_before * (100 + grow_pct) then 'growing' end
      ], null) as flags
    from areas a
  ),
  weeks as (
    select w.week,
      (select count(*) from public.jobs j where date_trunc('week', j.created_at) = w.week) as jobs_posted,
      (select coalesce(sum(j.workers_needed), 0) from public.jobs j
        where date_trunc('week', j.created_at) = w.week and j.status <> 'cancelled') as workers_asked,
      (select coalesce(sum(r.group_size), 0) from public.job_responses r join public.jobs j on j.id = r.job_id
        where r.status = 'accepted' and j.status <> 'cancelled'
          and date_trunc('week', j.created_at) = w.week) as workers_found,
      (select count(*) from public.profiles p where date_trunc('week', p.created_at) = w.week) as new_people,
      (select count(*) from public.complaints c where date_trunc('week', c.created_at) = w.week) as complaints,
      (select count(*) from public.strikes s
        where s.reason = 'no_show' and date_trunc('week', s.created_at) = w.week) as no_shows
    from generate_series(date_trunc('week', now()) - interval '11 weeks', date_trunc('week', now()),
                         interval '1 week') as w(week)
  ),
  work as (
    select j.work_type_id, wt.name_en, wt.name_mr, wt.grp,
           count(*) filter (where j.created_at >= cur_from) as jobs,
           count(*) filter (where j.created_at < cur_from) as jobs_before,
           coalesce(sum(j.workers_needed) filter (where j.created_at >= cur_from and j.status <> 'cancelled'), 0) as asked,
           coalesce(sum(j.filled) filter (where j.created_at >= cur_from and j.status <> 'cancelled'), 0) as filled,
           coalesce(avg(j.rate) filter (where j.created_at >= cur_from), 0)::integer as avg_rate
      from _j j join public.work_types wt on wt.id = j.work_type_id
     group by j.work_type_id, wt.name_en, wt.name_mr, wt.grp
  ),
  other_titles as (
    select lower(btrim(j.work_title)) as title, count(*) as jobs
      from public.jobs j
     where j.work_type_id = 'other' and j.created_at >= cur_from
     group by 1 order by 2 desc limit 10
  ),
  complaint_kinds as (
    select c.category::text as category,
           count(*) filter (where c.created_at >= cur_from) as new,
           count(*) filter (where c.status <> 'solved') as open,
           coalesce(max(extract(epoch from now() - c.created_at) / 86400)
                      filter (where c.status <> 'solved'), 0)::integer as oldest_open_days
      from public.complaints c
     group by 1
  ),
  open_complaints as (
    select c.number, c.category::text as category, c.status::text as status, c.created_at,
           coalesce(nullif(v.district, ''), '?') as district, coalesce(nullif(v.taluka, ''), '?') as taluka
      from public.complaints c
      left join public.jobs j on j.id = c.job_id
      left join public.places pl on pl.id = j.place_id
      left join public.villages v on v.id = pl.village_id
     where c.status <> 'solved'
     order by c.created_at
     limit 15
  ),
  missing_villages as (
    select lower(btrim(p.village_other)) as name, count(*) as people
      from public.profiles p
     where p.village_id is null and coalesce(btrim(p.village_other), '') <> ''
     group by 1 order by 2 desc limit 10
  )
  select jsonb_build_object(
    'days', d,
    'generated_at', now(),
    'totals', (select jsonb_object_agg(name, to_jsonb(totals) - 'name') from totals),
    'people', jsonb_build_object(
       'workers', (select count(*) from public.profiles where 'worker' = any (roles)),
       'farmers', (select count(*) from public.profiles where 'farmer' = any (roles)),
       'blocked', (select count(*) from public.profiles where blocked_until > now()),
       'with_eshram', (select count(*) from public.profiles where e_shram_uan is not null)),
    'areas', coalesce((select jsonb_agg(to_jsonb(a) order by cardinality(a.flags) desc, a.jobs desc,
                                        a.workers desc) from areas_flagged a), '[]'),
    'weeks', (select jsonb_agg(to_jsonb(w) order by w.week) from weeks w),
    'work_types', coalesce((select jsonb_agg(to_jsonb(w) order by w.jobs desc, w.name_en)
                              from work w where w.jobs + w.jobs_before > 0), '[]'),
    'other_titles', coalesce((select jsonb_agg(to_jsonb(o)) from other_titles o), '[]'),
    'complaint_kinds', coalesce((select jsonb_agg(to_jsonb(c)) from complaint_kinds c), '[]'),
    'open_complaints', coalesce((select jsonb_agg(to_jsonb(o)) from open_complaints o), '[]'),
    'missing_villages', coalesce((select jsonb_agg(to_jsonb(m)) from missing_villages m), '[]'),
    'thresholds', jsonb_build_object('min_workers', min_w, 'fill_pct', fill_pct,
                                     'noshow_pct', ns_pct, 'complaints', cmp_n, 'growth_pct', grow_pct)
  ) into result;

  return result;
end $$;

-- ---------------------------------------------------------------------
-- Admin phone numbers. The repository is public, so admin numbers are
-- not written in git: the owner adds them once in Supabase's SQL Editor:
--   insert into public.admin_phones (phone) values ('98XXXXXXXX');
-- Whoever logs in with that number (10 digits, no +91) is an admin.
-- Nobody can read or change this list through the app.
-- ---------------------------------------------------------------------
create table public.admin_phones (
  phone     text primary key check (phone ~ '^[0-9]{10}$'),
  added_at  timestamptz not null default now()
);
alter table public.admin_phones enable row level security;
revoke all on public.admin_phones from public, anon, authenticated;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.admins a where a.user_id = auth.uid())
      or exists (select 1 from public.admin_phones ap
                   join public.profiles p on right(regexp_replace(p.phone, '[^0-9]', '', 'g'), 10) = ap.phone
                  where p.id = auth.uid())
$$;

revoke execute on function public._taken(uuid) from public, anon, authenticated;
revoke execute on function public.accept_job(uuid, integer) from public, anon;
revoke execute on function public.worker_current_job(uuid) from public, anon;
revoke execute on function public.worker_my_jobs() from public, anon;
revoke execute on function public.check_in(uuid, text, double precision, double precision, integer, boolean, timestamptz, integer) from public, anon;
revoke execute on function public.job_workers(uuid) from public, anon;
grant execute on function public.accept_job(uuid, integer) to authenticated;
grant execute on function public.worker_current_job(uuid) to authenticated;
grant execute on function public.worker_my_jobs() to authenticated;
grant execute on function public.check_in(uuid, text, double precision, double precision, integer, boolean, timestamptz, integer) to authenticated;
grant execute on function public.job_workers(uuid) to authenticated;

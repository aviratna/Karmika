-- Kaam Mitra · Phase 2: pay changes, bids and "pay raised" priority
-- (screens 6 and 7).
--
-- * The farmer can allow bids on a job for a time limit (setting
--   bid_limits: 1h, 3h, 6h, next_morning). Bids close at that time, and
--   never later than the work's start.
-- * A worker either accepts at the posted rate or asks their own rate,
--   between bid_min_pct and bid_max_pct of the posted rate.
-- * The farmer accepts a bid (that worker is coming at their asked rate)
--   or rejects it. Bids still open at the time limit are closed by the
--   5-minute maintenance job (status 'rejected').
-- * Raising the pay gives priority: for pay_raised_top_hours the job is
--   first in workers' lists, with the old rate shown, and workers who said
--   "No" before the raise see it again.

alter table public.jobs
  add column previous_rate integer,
  add column rate_raised_at timestamptz;

-- ---------------------------------------------------------------------
-- Change the pay. Raised: priority. Lowered: accepted workers are asked
-- again (as before). Workers whose accepted bid is above the new rate keep
-- their own rate.
-- ---------------------------------------------------------------------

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
  if p_rate = j.rate then
    return;
  end if;
  update public.jobs
     set rate = p_rate,
         previous_rate = case when p_rate > j.rate then j.rate else null end,
         rate_raised_at = case when p_rate > j.rate then now() else null end
   where id = p_job;
  if p_rate < j.rate and public.setting_bool('rate_lowered_reask') then
    update public.job_responses
       set needs_reconfirm = true,
           reconfirm_by = now() + make_interval(hours => public.setting_int('reconfirm_hours'))
     where job_id = p_job and status = 'accepted';
  elsif p_rate >= j.rate then
    update public.job_responses set agreed_rate = greatest(coalesce(agreed_rate, 0), p_rate)
     where job_id = p_job and status = 'accepted';
  end if;
end $$;


-- When a bid time limit ends: 1h / 3h / 6h from now, or the next
-- bid_next_morning_hour (India time) at least an hour away. Never after
-- the work starts.
create function public._bid_close_time(p_limit text, p_starts timestamptz) returns timestamptz
language plpgsql stable set search_path = '' as $$
declare
  local_now timestamp := now() at time zone 'Asia/Kolkata';
  morning timestamp;
  t timestamptz;
begin
  if p_limit is null or not (public.setting('bid_limits') ? p_limit) then
    raise exception 'bid limit % not allowed', p_limit using errcode = 'KM003';
  end if;
  if p_limit = 'next_morning' then
    morning := date_trunc('day', local_now) + make_interval(hours => public.setting_int('bid_next_morning_hour'));
    if morning <= local_now + interval '1 hour' then
      morning := morning + interval '1 day';
    end if;
    t := morning at time zone 'Asia/Kolkata';
  else
    t := now() + make_interval(hours => substring(p_limit from '^(\d+)h$')::integer);
  end if;
  return least(t, p_starts);
end $$;

-- Farmer allows (or stops) bids on their job. Returns when bids close.
-- Stopping bids closes the open ones.
create function public.set_job_bidding(p_job uuid, p_allow boolean, p_limit text default null)
returns timestamptz
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  closes timestamptz;
begin
  if not public.setting_bool('feature_bidding') then
    raise exception 'bidding is switched off' using errcode = 'KM010';
  end if;
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status not in ('open', 'filled') or j.starts_at <= now() then
    raise exception 'job already %', j.status using errcode = 'KM004';
  end if;
  if p_allow then
    closes := public._bid_close_time(p_limit, j.starts_at);
    update public.jobs set bidding_allowed = true, bid_closes_at = closes where id = p_job;
  else
    update public.jobs set bidding_allowed = false, bid_closes_at = null where id = p_job;
    update public.job_responses set status = 'rejected', responded_at = now()
     where job_id = p_job and status = 'bid';
  end if;
  return closes;
end $$;

-- Worker asks their own rate. Asking again changes the bid.
create function public.place_bid(p_job uuid, p_amount integer) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
begin
  perform public._require_not_blocked(me);
  select * into j from public.jobs where id = p_job;
  if j.id is null or j.status <> 'open' or j.starts_at <= now() then
    raise exception 'job not open' using errcode = 'KM004';
  end if;
  if j.employer_id = me then
    raise exception 'cannot bid on your own job' using errcode = 'KM009';
  end if;
  if not j.bidding_allowed or j.bid_closes_at is null or j.bid_closes_at <= now() then
    raise exception 'bids are closed' using errcode = 'KM010';
  end if;
  if p_amount is null
     or p_amount < ceil(j.rate * public.setting_int('bid_min_pct') / 100.0)
     or p_amount > floor(j.rate * public.setting_int('bid_max_pct') / 100.0) then
    raise exception 'bid outside % to %',
      ceil(j.rate * public.setting_int('bid_min_pct') / 100.0),
      floor(j.rate * public.setting_int('bid_max_pct') / 100.0) using errcode = 'KM003';
  end if;
  if exists (select 1 from public.job_responses
             where job_id = p_job and worker_id = me and status = 'accepted') then
    raise exception 'already coming' using errcode = 'KM004';
  end if;
  insert into public.job_responses (job_id, worker_id, status, bid_amount, group_size)
  values (p_job, me, 'bid', p_amount, 1)
  on conflict (job_id, worker_id) do update
    set status = 'bid', bid_amount = excluded.bid_amount, responded_at = now(),
        group_size = 1, needs_reconfirm = false, reconfirm_by = null;
end $$;

-- Farmer accepts a bid: that worker is coming at their asked rate.
create function public.accept_bid(p_job uuid, p_worker uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  r public.job_responses;
  taken integer;
begin
  select * into j from public.jobs where id = p_job for update;
  if j.id is null or j.employer_id <> me then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status <> 'open' or j.starts_at <= now() then
    raise exception 'job not open' using errcode = 'KM004';
  end if;
  select * into r from public.job_responses where job_id = p_job and worker_id = p_worker for update;
  if r.status is distinct from 'bid' then
    raise exception 'no open bid from this worker' using errcode = 'KM004';
  end if;
  if j.bid_closes_at is null or j.bid_closes_at <= now() then
    raise exception 'bids are closed' using errcode = 'KM010';
  end if;
  taken := public._taken(p_job);
  if taken + 1 > j.workers_needed then
    raise exception 'job full' using errcode = 'KM004';
  end if;
  update public.job_responses
     set status = 'accepted', agreed_rate = r.bid_amount, responded_at = now(), group_size = 1
   where job_id = p_job and worker_id = p_worker;
  if taken + 1 >= j.workers_needed then
    update public.jobs set status = 'filled' where id = p_job;
  end if;
  update public.profiles set roles = array_append(roles, 'worker')
   where id = p_worker and not ('worker' = any (roles));
end $$;

-- Farmer says no to a bid. The worker can still accept the posted rate.
create function public.reject_bid(p_job uuid, p_worker uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
begin
  if not exists (select 1 from public.jobs where id = p_job and employer_id = me) then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  update public.job_responses set status = 'rejected', responded_at = now()
   where job_id = p_job and worker_id = p_worker and status = 'bid';
  if not found then
    raise exception 'no open bid from this worker' using errcode = 'KM004';
  end if;
end $$;

-- Close bids whose time limit has passed, or whose job is no longer open.
create function public.close_expired_bids() returns integer
language plpgsql security definer set search_path = '' as $$
declare
  n integer;
begin
  update public.job_responses r set status = 'rejected', responded_at = now()
    from public.jobs j
   where j.id = r.job_id and r.status = 'bid'
     and (j.bid_closes_at is null or j.bid_closes_at <= now() or j.status <> 'open');
  get diagnostics n = row_count;
  return n;
end $$;

do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    begin
      create extension if not exists pg_cron;
      perform cron.schedule('kaam-mitra-close-bids', '*/5 * * * *', 'select public.close_expired_bids()');
    exception when others then
      raise notice 'pg_cron not usable here: %', sqlerrm;
    end;
  end if;
end $$;

-- The worker's job list: pay raised first, with bid details.
drop function public.jobs_near_me();
create function public.jobs_near_me() returns table (
  job_id uuid, work_type_id text, workers_needed integer, workers_taken integer,
  starts_at timestamptz, rate integer, village_id text, distance_m integer,
  employer_id uuid, employer_name text, employer_rating numeric, transport_provided boolean,
  work_title text, description text,
  previous_rate integer, pay_raised boolean, bid_closes_at timestamptz,
  my_bid integer, my_bid_status public.response_status)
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
         e.id, e.name, e.rating_avg, j.transport_provided, j.work_title, j.description,
         case when raised then j.previous_rate end, raised,
         case when j.bidding_allowed and j.bid_closes_at > now() then j.bid_closes_at end,
         mine.bid_amount, mine.status
    from public.jobs j
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
    left join public.job_responses mine on mine.job_id = j.id and mine.worker_id = me
    cross join lateral (select j.rate_raised_at is not null
         and j.rate_raised_at > now() - make_interval(hours => public.setting_int('pay_raised_top_hours'))
         as raised) pr
   where j.status = 'open' and j.starts_at > now() and j.employer_id <> me
     and (not exists (select 1 from public.worker_work_types w where w.user_id = me)
          or j.work_type_id in (select w.work_type_id from public.worker_work_types w where w.user_id = me))
     -- already coming; or said "No" (shown again if the pay was raised after)
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me
                       and (r.status = 'accepted'
                            or (r.status = 'declined'
                                and (j.rate_raised_at is null or r.responded_at > j.rate_raised_at))))
     -- cancelled late (with a strike): stays hidden
     and not exists (select 1 from public.job_responses r
                     where r.job_id = j.id and r.worker_id = me and r.status = 'cancelled'
                       and exists (select 1 from public.cancellations c
                                   where c.job_id = j.id and c.user_id = me and c.strike_given))
     and (home is null
          or extensions.st_dwithin(home, pl.location, public.setting_int('alert_radius_km') * 1000))
   order by raised desc, j.starts_at, 8 nulls last;
end $$;

drop function public.farmer_current_job(uuid);
create function public.farmer_current_job(p_job uuid default null) returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, place_lat double precision, place_lng double precision,
  radius_m integer, work_title text, description text,
  bidding_allowed boolean, bid_closes_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, j.rate, pl.village_id, j.status,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m')), j.work_title, j.description,
         j.bidding_allowed, j.bid_closes_at
    from public.jobs j join public.places pl on pl.id = j.place_id
   where j.employer_id = auth.uid()
     and (p_job is null or j.id = p_job)
     and (p_job is not null or j.status in ('open', 'filled', 'started')
          or (j.status = 'finished' and j.finished_at > now() - interval '2 days'))
   order by (j.status = 'finished'), j.starts_at desc
   limit 1
$$;


revoke execute on function public._bid_close_time(text, timestamptz) from public, anon, authenticated;
revoke execute on function public.close_expired_bids() from public, anon, authenticated;
revoke execute on function public.set_job_bidding(uuid, boolean, text) from public, anon;
revoke execute on function public.place_bid(uuid, integer) from public, anon;
revoke execute on function public.accept_bid(uuid, uuid) from public, anon;
revoke execute on function public.reject_bid(uuid, uuid) from public, anon;
revoke execute on function public.jobs_near_me() from public, anon;
revoke execute on function public.farmer_current_job(uuid) from public, anon;
grant execute on function public.set_job_bidding(uuid, boolean, text) to authenticated;
grant execute on function public.place_bid(uuid, integer) to authenticated;
grant execute on function public.accept_bid(uuid, uuid) to authenticated;
grant execute on function public.reject_bid(uuid, uuid) to authenticated;
grant execute on function public.jobs_near_me() to authenticated;
grant execute on function public.farmer_current_job(uuid) to authenticated;

-- Bids are ready: switch them on (Phase 2 step 2). Admins can switch them
-- off again in the settings.
update public.settings set value = 'true'::jsonb, description = 'Allow bids (Phase 2)'
 where key = 'feature_bidding';

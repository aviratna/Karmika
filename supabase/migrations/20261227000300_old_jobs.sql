-- Kaam Mitra: old jobs never started are "missed", not "waiting".
--
-- A job that never started (open or filled) more than job_stale_hours
-- after its start time:
--   * is no longer anyone's current job (home shows the next one),
--   * shows as "expired" (Missed / over) in My work and Work I gave,
--   * if still open, is marked expired every 15 minutes (expire_old_jobs).

create function public._job_stale(p_status public.job_status, p_starts timestamptz) returns boolean
language sql stable set search_path = '' as $$
  select p_status = 'expired'
      or (p_status in ('open', 'filled')
          and p_starts < now() - make_interval(hours => public.setting_int('job_stale_hours')))
$$;

-- What the lists show: an old job never started reads "expired".
create function public._job_shown_status(p_status public.job_status, p_starts timestamptz)
returns public.job_status
language sql stable set search_path = '' as $$
  select case when public._job_stale(p_status, p_starts) then 'expired'::public.job_status else p_status end
$$;

create or replace function public.expire_old_jobs() returns integer
language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
  update public.jobs set status = 'expired'
   where status = 'open'
     and starts_at < now() - make_interval(hours => public.setting_int('job_stale_hours'));
  get diagnostics n = row_count;
  return n;
end $$;

create or replace function public.worker_current_job(p_job uuid default null) returns table (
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
     and (p_job is not null or not public._job_stale(j.status, j.starts_at))
     and (p_job is not null or j.status <> 'finished'
          or (rc.id is not null and j.finished_at > now() - interval '2 days'
              and (rc.worker_response is null
                   or not exists (select 1 from public.ratings rt
                                  where rt.job_id = j.id and rt.from_user = auth.uid()))))
   -- Work going on first, then the next one coming, then finished ones.
   order by (j.status = 'finished'), (j.status = 'started') desc, j.starts_at
   limit 1
$$;

create or replace function public.farmer_current_job(p_job uuid default null) returns table (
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
     and (p_job is not null
          or (j.status in ('open', 'filled', 'started') and not public._job_stale(j.status, j.starts_at))
          or (j.status = 'finished' and j.finished_at > now() - interval '2 days'))
   order by (j.status = 'finished'), (j.status = 'started') desc, j.starts_at
   limit 1
$$;

create or replace function public.worker_my_jobs() returns table (
  job_id uuid, work_type_id text, work_title text, starts_at timestamptz, rate integer,
  status public.job_status, village_id text, farmer_name text, checked_in boolean,
  receipt_answer public.receipt_answer, group_size integer)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.work_title, j.starts_at, coalesce(r.agreed_rate, j.rate),
         public._job_shown_status(j.status, j.starts_at),
         pl.village_id, e.name, a.check_in_at is not null, rc.worker_response, r.group_size
    from public.job_responses r
    join public.jobs j on j.id = r.job_id
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
    left join public.attendance a on a.job_id = j.id and a.worker_id = r.worker_id
    left join public.receipts rc on rc.job_id = j.id and rc.worker_id = r.worker_id
    cross join lateral (select j.status in ('open', 'filled', 'started')
                               and not public._job_stale(j.status, j.starts_at) as active) x
   where r.worker_id = auth.uid() and r.status = 'accepted'
     and (j.status in ('open', 'filled', 'started') or j.starts_at > now() - interval '30 days')
   order by x.active desc, case when x.active then j.starts_at end, j.starts_at desc
   limit 50
$$;

create or replace function public.farmer_my_jobs() returns table (
  job_id uuid, work_type_id text, work_title text, workers_needed integer, accepted integer,
  starts_at timestamptz, rate integer, status public.job_status, village_id text)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.work_title, j.workers_needed,
         public._taken(j.id),
         j.starts_at, j.rate, public._job_shown_status(j.status, j.starts_at), pl.village_id
    from public.jobs j
    join public.places pl on pl.id = j.place_id
    cross join lateral (select j.status in ('open', 'filled', 'started')
                               and not public._job_stale(j.status, j.starts_at) as active) x
   where j.employer_id = auth.uid()
     and (j.status in ('open', 'filled', 'started') or j.starts_at > now() - interval '30 days')
   order by x.active desc, case when x.active then j.starts_at end, j.starts_at desc
   limit 50
$$;

revoke execute on function public._job_stale(public.job_status, timestamptz) from public, anon, authenticated;
revoke execute on function public._job_shown_status(public.job_status, timestamptz) from public, anon, authenticated;
revoke execute on function public.expire_old_jobs() from public, anon, authenticated;

do $$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    begin
      perform cron.schedule('kaam-mitra-expire-jobs', '*/15 * * * *', 'select public.expire_old_jobs()');
    exception when others then
      raise notice 'pg_cron not usable here: %', sqlerrm;
    end;
  end if;
end $$;

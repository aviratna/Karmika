-- Kaam Mitra · "My work" lists on the home screen.
--
-- The worker sees the work they accepted, the farmer the work they asked
-- for; tapping one opens that job on the usual screens (who is coming,
-- start code, check-in, attendance, receipt). For that, the two
-- "current job" reads take the job to show (p_job); without it they pick
-- the current one as before.

drop function public.farmer_current_job();
drop function public.worker_current_job();

create function public.farmer_current_job(p_job uuid default null) returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, place_lat double precision, place_lng double precision,
  radius_m integer, work_title text, description text)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, j.rate, pl.village_id, j.status,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m')), j.work_title, j.description
    from public.jobs j join public.places pl on pl.id = j.place_id
   where j.employer_id = auth.uid()
     and (p_job is null or j.id = p_job)
     and (p_job is not null or j.status in ('open', 'filled', 'started')
          or (j.status = 'finished' and j.finished_at > now() - interval '2 days'))
   order by (j.status = 'finished'), j.starts_at desc
   limit 1
$$;

create function public.worker_current_job(p_job uuid default null) returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, farmer_id uuid, farmer_name text,
  farmer_rating numeric, farmer_phone text, place_lat double precision, place_lng double precision,
  radius_m integer, checked_in_at timestamptz, needs_reconfirm boolean,
  receipt_id uuid, receipt_answer public.receipt_answer, rated_farmer boolean,
  work_title text, description text)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, r.agreed_rate, pl.village_id, j.status,
         e.id, e.name, e.rating_avg, e.phone,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m')),
         a.check_in_at, r.needs_reconfirm, rc.id, rc.worker_response,
         exists (select 1 from public.ratings rt
                 where rt.job_id = j.id and rt.from_user = auth.uid() and rt.to_user = e.id),
         j.work_title, j.description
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

-- Work the farmer asked for: coming and going on first, then the last
-- 30 days.
create function public.farmer_my_jobs() returns table (
  job_id uuid, work_type_id text, work_title text, workers_needed integer, accepted integer,
  starts_at timestamptz, rate integer, status public.job_status, village_id text)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.work_title, j.workers_needed,
         (select count(*)::integer from public.job_responses r where r.job_id = j.id and r.status = 'accepted'),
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

-- Work the worker accepted: coming first, then the last 30 days.
create function public.worker_my_jobs() returns table (
  job_id uuid, work_type_id text, work_title text, starts_at timestamptz, rate integer,
  status public.job_status, village_id text, farmer_name text, checked_in boolean,
  receipt_answer public.receipt_answer)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.work_title, j.starts_at, coalesce(r.agreed_rate, j.rate), j.status,
         pl.village_id, e.name, a.check_in_at is not null, rc.worker_response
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

revoke execute on function public.farmer_current_job(uuid) from public, anon;
revoke execute on function public.worker_current_job(uuid) from public, anon;
revoke execute on function public.farmer_my_jobs() from public, anon;
revoke execute on function public.worker_my_jobs() from public, anon;
grant execute on function public.farmer_current_job(uuid) to authenticated;
grant execute on function public.worker_current_job(uuid) to authenticated;
grant execute on function public.farmer_my_jobs() to authenticated;
grant execute on function public.worker_my_jobs() to authenticated;

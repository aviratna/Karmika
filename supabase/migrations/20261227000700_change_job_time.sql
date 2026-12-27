-- Kaam Mitra: the farmer can change the start time on "Change price /
-- time". Workers already coming are asked "Still coming?" in the app (and
-- by a phone alert), as when the pay is lowered; until they answer they
-- can cancel without a strike. reconfirm_reason says which: rate / time.
alter table public.job_responses add column reconfirm_reason text
  check (reconfirm_reason in ('rate', 'time'));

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
       set needs_reconfirm = true, reconfirm_reason = 'rate',
           reconfirm_by = now() + make_interval(hours => public.setting_int('reconfirm_hours'))
     where job_id = p_job and status = 'accepted';
  elsif p_rate >= j.rate then
    update public.job_responses set agreed_rate = greatest(coalesce(agreed_rate, 0), p_rate)
     where job_id = p_job and status = 'accepted';
  end if;
end $$;

create function public.change_job_time(p_job uuid, p_starts timestamptz) returns void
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
  if p_starts is null or p_starts <= now() then
    raise exception 'start time has passed' using errcode = 'KM010';
  end if;
  if p_starts = j.starts_at then
    return;
  end if;
  update public.jobs set starts_at = p_starts where id = p_job;
  update public.job_responses
     set needs_reconfirm = true, reconfirm_reason = 'time',
         reconfirm_by = least(p_starts, now() + make_interval(hours => public.setting_int('reconfirm_hours')))
   where job_id = p_job and status = 'accepted';
end $$;

create or replace function public.reconfirm_job(p_job uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := public._me();
begin
  update public.job_responses r
     set needs_reconfirm = false, reconfirm_by = null, reconfirm_reason = null, agreed_rate = j.rate
    from public.jobs j
   where r.job_id = p_job and j.id = r.job_id and r.worker_id = me
     and r.status = 'accepted' and r.needs_reconfirm;
  if not found then
    raise exception 'nothing to confirm' using errcode = 'KM004';
  end if;
end $$;

drop function public.worker_current_job(uuid);
create function public.worker_current_job(p_job uuid default null) returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, farmer_id uuid, farmer_name text,
  farmer_rating numeric, farmer_phone text, place_lat double precision, place_lng double precision,
  radius_m integer, checked_in_at timestamptz, needs_reconfirm boolean,
  receipt_id uuid, receipt_answer public.receipt_answer, rated_farmer boolean,
  work_title text, description text, group_size integer, reconfirm_reason text)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, r.agreed_rate, pl.village_id, j.status,
         e.id, e.name, e.rating_avg, e.phone,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m')),
         a.check_in_at, r.needs_reconfirm, rc.id, rc.worker_response,
         exists (select 1 from public.ratings rt
                 where rt.job_id = j.id and rt.from_user = auth.uid() and rt.to_user = e.id),
         j.work_title, j.description, r.group_size, r.reconfirm_reason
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
revoke execute on function public.worker_current_job(uuid) from public, anon;
grant execute on function public.worker_current_job(uuid) to authenticated;
revoke execute on function public.change_job_time(uuid, timestamptz) from public, anon;
grant execute on function public.change_job_time(uuid, timestamptz) to authenticated;

-- Kaam Mitra · what the screens read (step 6).
--
-- Each function returns only what the screen shows, for the signed-in
-- person, so phone numbers and farm pins never leak to the wrong people.

-- The farmer's farm. First time: made at the phone's position, or at the
-- village if the phone has no GPS fix. "Start work" later moves the pin to
-- where the farmer really stands.
create or replace function public.my_farm_place(
  p_lat double precision default null, p_lng double precision default null)
returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  v uuid;
  here extensions.geography;
begin
  select id into v from public.places where owner_id = me order by created_at desc limit 1;
  if v is not null then
    return v;
  end if;
  if p_lat is not null and p_lng is not null then
    here := extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography;
  else
    select vl.location into here from public.profiles p join public.villages vl on vl.id = p.village_id
     where p.id = me;
  end if;
  if here is null then
    raise exception 'need a location for the farm' using errcode = 'KM003';
  end if;
  insert into public.places (owner_id, village_id, location)
  values (me, (select village_id from public.profiles where id = me), here)
  returning id into v;
  return v;
end $$;

-- The farmer's job to show now: a job still running first, else one that
-- finished in the last 2 days (for ratings). Empty if none.
create or replace function public.farmer_current_job() returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, place_lat double precision, place_lng double precision,
  radius_m integer)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, j.rate, pl.village_id, j.status,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m'))
    from public.jobs j join public.places pl on pl.id = j.place_id
   where j.employer_id = auth.uid()
     and (j.status in ('open', 'filled', 'started')
          or (j.status = 'finished' and j.finished_at > now() - interval '2 days'))
   order by (j.status = 'finished'), j.starts_at desc
   limit 1
$$;

-- Everyone who answered the farmer's job, with attendance and receipt.
-- The phone number is given only for workers who accepted.
create or replace function public.job_workers(p_job uuid) returns table (
  worker_id uuid, name text, rating numeric, jobs_done integer, distance_m integer,
  status public.response_status, bid_amount integer, phone text,
  check_in_at timestamptz, method public.attend_method, absent boolean, confirmed boolean,
  receipt_id uuid, rated boolean)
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
                 where rt.job_id = p_job and rt.from_user = auth.uid() and rt.to_user = r.worker_id)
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

-- The worker's accepted job to show now: one not finished yet, else a
-- finished one whose receipt or rating is still to do. Empty if none.
create or replace function public.worker_current_job() returns table (
  job_id uuid, work_type_id text, workers_needed integer, starts_at timestamptz, rate integer,
  village_id text, status public.job_status, farmer_id uuid, farmer_name text,
  farmer_rating numeric, farmer_phone text, place_lat double precision, place_lng double precision,
  radius_m integer, checked_in_at timestamptz, needs_reconfirm boolean,
  receipt_id uuid, receipt_answer public.receipt_answer, rated_farmer boolean)
language sql stable security definer set search_path = '' as $$
  select j.id, j.work_type_id, j.workers_needed, j.starts_at, r.agreed_rate, pl.village_id, j.status,
         e.id, e.name, e.rating_avg, e.phone,
         extensions.st_y(pl.location::extensions.geometry), extensions.st_x(pl.location::extensions.geometry),
         coalesce(pl.geofence_m, public.setting_int('checkin_radius_m')),
         a.check_in_at, r.needs_reconfirm, rc.id, rc.worker_response,
         exists (select 1 from public.ratings rt
                 where rt.job_id = j.id and rt.from_user = auth.uid() and rt.to_user = e.id)
    from public.job_responses r
    join public.jobs j on j.id = r.job_id
    join public.places pl on pl.id = j.place_id
    join public.profiles e on e.id = j.employer_id
    left join public.attendance a on a.job_id = j.id and a.worker_id = r.worker_id
    left join public.receipts rc on rc.job_id = j.id and rc.worker_id = r.worker_id
   where r.worker_id = auth.uid() and r.status = 'accepted' and j.status <> 'cancelled'
     and (j.status <> 'finished'
          or (rc.id is not null and j.finished_at > now() - interval '2 days'
              and (rc.worker_response is null
                   or not exists (select 1 from public.ratings rt
                                  where rt.job_id = j.id and rt.from_user = auth.uid()))))
   order by (j.status = 'finished'), j.starts_at
   limit 1
$$;

-- Choose the work types for alerts (screen 3) in one go.
create or replace function public.set_alert_work_types(p_ids text[]) returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := public._me();
begin
  delete from public.worker_work_types where user_id = me;
  insert into public.worker_work_types (user_id, work_type_id)
  select me, w.id from public.work_types w where w.id = any (coalesce(p_ids, '{}')) and w.active;
end $$;

-- Delete my account and everything about me (privacy law). Jobs I posted
-- and my check-ins, receipts and ratings go with it.
create or replace function public.delete_my_account() returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := public._me();
begin
  delete from auth.users where id = me;
end $$;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.is_admin() to anon;
grant execute on function public.my_farm_place(double precision, double precision),
  public.farmer_current_job(), public.job_workers(uuid), public.worker_current_job(),
  public.set_alert_work_types(text[]), public.delete_my_account()
to authenticated;

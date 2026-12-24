-- Kaam Mitra · Phase 2 step 5: book a vehicle (screen 11).
--
-- The farmer books a vehicle for the workers of their job: chooses auto,
-- pickup or trolley and the village where workers wait; sees online
-- drivers nearby with "minutes away" and the fare at that driver's own
-- rate; books one. The driver answers on screen 13. The job's accepted
-- workers see the pickup time and place once the driver has accepted.
-- Fares are always worked out here, never taken from the phone.

create function public._ride_fare(p_rate integer, p_distance_m double precision) returns integer
language sql stable set search_path = '' as $$
  select greatest(public.setting_int('fare_minimum'),
                  round(p_rate * p_distance_m * public.setting_int('road_factor_pct') / 100.0 / 1000)::integer)
$$;

create function public._minutes_away(p_distance_m double precision) returns integer
language sql stable set search_path = '' as $$
  select greatest(2, ceil(p_distance_m * public.setting_int('road_factor_pct') / 100.0 / 1000
                          / public.setting_int('ride_speed_kmh') * 60)::integer)
$$;

-- The job, checked: mine, still on, and the pickup still ahead.
create function public._ride_job(p_job uuid) returns public.jobs
language plpgsql stable set search_path = '' as $$
declare j public.jobs;
begin
  if not public.setting_bool('feature_vehicles') then
    raise exception 'vehicles are switched off' using errcode = 'KM010';
  end if;
  select * into j from public.jobs where id = p_job;
  if j.id is null or j.employer_id <> public._me() then
    raise exception 'not your job' using errcode = 'KM009';
  end if;
  if j.status not in ('open', 'filled')
     or j.starts_at - make_interval(mins => public.setting_int('ride_pickup_before_min')) <= now() then
    raise exception 'too late to book a vehicle for this job' using errcode = 'KM004';
  end if;
  return j;
end $$;

-- Online drivers with this vehicle type near the pickup village.
create function public.ride_drivers(p_job uuid, p_type text, p_pickup_village text) returns table (
  driver_id uuid, name text, rating numeric, seats integer, distance_m integer,
  minutes_away integer, trip_m integer, fare integer)
language plpgsql stable security definer set search_path = '' as $$
declare
  j public.jobs := public._ride_job(p_job);
  pickup extensions.geography;
  farm extensions.geography;
begin
  select location into pickup from public.villages where id = p_pickup_village;
  if pickup is null then
    raise exception 'unknown pickup village' using errcode = 'KM003';
  end if;
  select location into farm from public.places where id = j.place_id;
  return query
  select p.id, p.name, p.rating_avg, v.seats,
         round(extensions.st_distance(dl, pickup))::integer,
         public._minutes_away(extensions.st_distance(dl, pickup)),
         round(extensions.st_distance(pickup, farm) * public.setting_int('road_factor_pct') / 100.0)::integer,
         public._ride_fare(v.rate_per_km, extensions.st_distance(pickup, farm))
    from public.vehicles v
    join public.driver_status ds on ds.driver_id = v.driver_id and ds.online
    join public.profiles p on p.id = v.driver_id
    left join public.villages pv on pv.id = p.village_id
    cross join lateral (select coalesce(p.home_location, pv.location) as dl) d
   where v.type = p_type and p.id <> j.employer_id
     and (p.blocked_until is null or p.blocked_until < now())
     and d.dl is not null
     and extensions.st_dwithin(d.dl, pickup, public.setting_int('ride_search_km') * 1000)
   order by 5, 8
   limit 20;
end $$;

create function public.book_ride(p_job uuid, p_driver uuid, p_type text, p_pickup_village text,
                                 p_pickup_label text default '')
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  j public.jobs;
  d record;
  v public.vehicles;
  pickup extensions.geography;
  farm extensions.geography;
  pickup_at timestamptz;
  n integer;
  ride uuid;
begin
  perform public._require_not_blocked(me);
  j := public._ride_job(p_job);
  if exists (select 1 from public.rides where job_id = p_job and status in ('requested', 'accepted', 'started')) then
    raise exception 'a vehicle is already booked for this job' using errcode = 'KM004';
  end if;
  select * into d from public.ride_drivers(p_job, p_type, p_pickup_village) x where x.driver_id = p_driver;
  if d.driver_id is null then
    raise exception 'this driver is not available' using errcode = 'KM004';
  end if;
  select * into v from public.vehicles where driver_id = p_driver;
  select location into pickup from public.villages where id = p_pickup_village;
  select location into farm from public.places where id = j.place_id;
  pickup_at := j.starts_at - make_interval(mins => public.setting_int('ride_pickup_before_min'));
  n := least(j.workers_needed, v.seats);

  insert into public.rides (booked_by, job_id, driver_id, vehicle_id, seats, fare, distance_m, pickup_at)
  values (me, p_job, p_driver, v.id, n, d.fare, d.trip_m, pickup_at)
  returning id into ride;
  insert into public.ride_stops (ride_id, seq, label, village_id, location, workers, is_drop, stop_at) values
    (ride, 1, left(coalesce(p_pickup_label, ''), 80), p_pickup_village, pickup, n, false, pickup_at),
    (ride, 2, '', null, farm, 0, true,
     pickup_at + make_interval(mins => public._minutes_away(extensions.st_distance(pickup, farm))));
  update public.jobs set transport_provided = true where id = p_job;
  return ride;
end $$;

-- The farmer takes back a booking (before the trip starts).
create function public.cancel_ride(p_ride uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare r public.rides;
begin
  select * into r from public.rides where id = p_ride for update;
  if r.id is null or r.booked_by <> public._me() then
    raise exception 'not your booking' using errcode = 'KM009';
  end if;
  if r.status not in ('requested', 'accepted') then
    raise exception 'this booking cannot be cancelled now' using errcode = 'KM004';
  end if;
  update public.rides set status = 'cancelled' where id = p_ride;
  update public.jobs set transport_provided = false where id = r.job_id;
end $$;

-- The latest booking for a job: for the farmer who booked (any state), the
-- driver, and the job's accepted workers (only once the driver accepted).
-- The driver's phone is given to the farmer after accepting.
create function public.job_ride(p_job uuid) returns table (
  ride_id uuid, status text, pickup_at timestamptz, pickup_village text, pickup_label text,
  seats integer, fare integer, driver_name text, driver_rating numeric, driver_phone text,
  vehicle_type text, vehicle_number text)
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := public._me();
  r public.rides;
  booker boolean;
begin
  select * into r from public.rides x where x.job_id = p_job order by x.created_at desc limit 1;
  if r.id is null then
    return;
  end if;
  booker := r.booked_by = me;
  if not booker and r.driver_id <> me then
    if r.status not in ('accepted', 'started', 'done')
       or not exists (select 1 from public.job_responses jr
                       where jr.job_id = p_job and jr.worker_id = me and jr.status = 'accepted') then
      return;
    end if;
  end if;
  return query
  select r.id, r.status, r.pickup_at, s.village_id, s.label, r.seats,
         case when booker or r.driver_id = me then r.fare end,
         p.name, p.rating_avg,
         case when booker and r.status in ('accepted', 'started') then p.phone end,
         v.type, v.number
    from public.ride_stops s, public.profiles p, public.vehicles v
   where s.ride_id = r.id and s.seq = 1 and p.id = r.driver_id and v.id = r.vehicle_id;
end $$;

revoke execute on function public._ride_fare(integer, double precision) from public, anon, authenticated;
revoke execute on function public._minutes_away(double precision) from public, anon, authenticated;
revoke execute on function public._ride_job(uuid) from public, anon, authenticated;
revoke execute on function public.ride_drivers(uuid, text, text) from public, anon;
revoke execute on function public.book_ride(uuid, uuid, text, text, text) from public, anon;
revoke execute on function public.cancel_ride(uuid) from public, anon;
revoke execute on function public.job_ride(uuid) from public, anon;
grant execute on function public.ride_drivers(uuid, text, text) to authenticated;
grant execute on function public.book_ride(uuid, uuid, text, text, text) to authenticated;
grant execute on function public.cancel_ride(uuid) to authenticated;
grant execute on function public.job_ride(uuid) to authenticated;

-- Kaam Mitra · Phase 2 step 6: track the vehicle (screen 12).
--
-- Privacy (BUILD_GUIDE section 8): the driver's phone sends its position
-- only during an accepted or started trip, from ride_track_before_min
-- before pickup, and only while the driver's screen is open. Only the
-- latest position is kept (no history), and it is deleted when the trip
-- ends, is cancelled or is declined. Workers' positions are never sent:
-- "I'm at pickup" is a button, not GPS.

create table public.ride_live (
  ride_id     uuid primary key references public.rides (id) on delete cascade,
  location    extensions.geography(point, 4326) not null,
  accuracy_m  integer,
  at          timestamptz not null default now()
);

-- Workers who said "I'm at pickup".
create table public.ride_waiting (
  ride_id    uuid not null references public.rides (id) on delete cascade,
  worker_id  uuid not null references public.profiles (id) on delete cascade,
  at         timestamptz not null default now(),
  primary key (ride_id, worker_id)
);

alter table public.ride_live enable row level security;
alter table public.ride_waiting enable row level security;
revoke all on public.ride_live, public.ride_waiting from public, anon, authenticated;

-- No position is kept once a trip is over.
create function public._ride_forget_position() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.status in ('done', 'declined', 'cancelled') then
    delete from public.ride_live where ride_id = new.id;
  end if;
  return new;
end $$;
create trigger rides_forget_position after update of status on public.rides
  for each row execute function public._ride_forget_position();

-- The driver's phone, every ride_position_every_s seconds during a trip.
create function public.ride_position(p_ride uuid, p_lat double precision, p_lng double precision,
                                     p_accuracy_m integer default null)
returns boolean language plpgsql security definer set search_path = '' as $$
declare r public.rides;
begin
  select * into r from public.rides where id = p_ride;
  if r.id is null or r.driver_id <> public._me() then
    raise exception 'not your trip' using errcode = 'KM009';
  end if;
  if r.status not in ('accepted', 'started')
     or now() < r.pickup_at - make_interval(mins => public.setting_int('ride_track_before_min')) then
    return false; -- not sharing yet (or any more): the phone may stop sending
  end if;
  if p_lat not between -90 and 90 or p_lng not between -180 and 180 then
    raise exception 'bad position' using errcode = 'KM003';
  end if;
  insert into public.ride_live (ride_id, location, accuracy_m, at)
  values (p_ride, extensions.st_setsrid(extensions.st_makepoint(p_lng, p_lat), 4326)::extensions.geography,
          p_accuracy_m, now())
  on conflict (ride_id) do update
    set location = excluded.location, accuracy_m = excluded.accuracy_m, at = now();
  return true;
end $$;

-- Who may see a ride: the booker, the driver, and the job's accepted workers.
create function public._ride_viewer(r public.rides, p_me uuid) returns boolean
language sql stable set search_path = '' as $$
  select r.booked_by = p_me or r.driver_id = p_me
      or exists (select 1 from public.job_responses jr
                  where jr.job_id = r.job_id and jr.worker_id = p_me and jr.status = 'accepted')
$$;

-- Screen 12 in one read: the vehicle (if fresh), the pickup, the farm,
-- minutes away, the driver card and whether I said "I'm at pickup".
create function public.ride_track(p_job uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := public._me();
  r public.rides;
  pickup public.ride_stops;
  farm public.ride_stops;
  live public.ride_live;
  v public.vehicles;
  d public.profiles;
begin
  select * into r from public.rides x
   where x.job_id = p_job and x.status in ('accepted', 'started')
   order by x.created_at desc limit 1;
  if r.id is null or not public._ride_viewer(r, me) then
    return null;
  end if;
  select * into pickup from public.ride_stops where ride_id = r.id and seq = 1;
  select * into farm from public.ride_stops where ride_id = r.id and is_drop;
  select * into live from public.ride_live
   where ride_id = r.id and at > now() - make_interval(mins => public.setting_int('ride_position_fresh_min'));
  select * into v from public.vehicles where id = r.vehicle_id;
  select * into d from public.profiles where id = r.driver_id;
  return jsonb_build_object(
    'ride_id', r.id, 'status', r.status, 'pickup_at', r.pickup_at,
    'pickup_label', pickup.label, 'pickup_village', pickup.village_id, 'picked_up', pickup.ticked_at is not null,
    'pickup_lat', extensions.st_y(pickup.location::extensions.geometry),
    'pickup_lng', extensions.st_x(pickup.location::extensions.geometry),
    'farm_lat', extensions.st_y(farm.location::extensions.geometry),
    'farm_lng', extensions.st_x(farm.location::extensions.geometry),
    'vehicle_lat', extensions.st_y(live.location::extensions.geometry),
    'vehicle_lng', extensions.st_x(live.location::extensions.geometry),
    'vehicle_at', live.at,
    -- Minutes to the pickup before it, to the farm after it.
    'distance_m', case when live.ride_id is null then null else round(extensions.st_distance(live.location,
                    case when pickup.ticked_at is null then pickup.location else farm.location end))::integer end,
    'minutes', case when live.ride_id is null then null else public._minutes_away(extensions.st_distance(live.location,
                    case when pickup.ticked_at is null then pickup.location else farm.location end)) end,
    'driver_name', d.name, 'driver_rating', d.rating_avg, 'driver_phone', d.phone,
    'vehicle_type', v.type, 'vehicle_number', v.number, 'vehicle_seats', v.seats, 'seats', r.seats,
    'i_am_waiting', exists (select 1 from public.ride_waiting where ride_id = r.id and worker_id = me));
end $$;

-- A worker on the job says "I'm at pickup". The driver sees how many wait.
create function public.at_pickup(p_ride uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  r public.rides;
begin
  select * into r from public.rides where id = p_ride;
  if r.id is null or not exists (select 1 from public.job_responses jr
                                  where jr.job_id = r.job_id and jr.worker_id = me and jr.status = 'accepted') then
    raise exception 'not your ride' using errcode = 'KM009';
  end if;
  if r.status not in ('accepted', 'started') then
    raise exception 'this ride is not running' using errcode = 'KM004';
  end if;
  insert into public.ride_waiting (ride_id, worker_id) values (p_ride, me) on conflict do nothing;
end $$;

-- The driver's screen also shows how many wait at the pickup.
create or replace function public.driver_home() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := public._me();
  home extensions.geography;
  today date := (now() at time zone 'Asia/Kolkata')::date;
  trip uuid;
begin
  select coalesce(p.home_location, v.location) into home
    from public.profiles p left join public.villages v on v.id = p.village_id where p.id = me;

  select r.id into trip from public.rides r
   where r.driver_id = me and r.status in ('accepted', 'started')
   order by (r.status = 'started') desc, r.pickup_at
   limit 1;

  return jsonb_build_object(
    'online', coalesce((select online from public.driver_status where driver_id = me), false),
    'vehicle', (select jsonb_build_object('type', type, 'seats', seats, 'number', number, 'rate_per_km', rate_per_km)
                  from public.vehicles where driver_id = me),
    'offers', coalesce((
      select jsonb_agg(jsonb_build_object(
               'ride_id', r.id, 'workers', r.seats, 'fare', r.fare, 'distance_m', r.distance_m,
               'pickup_at', r.pickup_at, 'from_label', s.label, 'from_village', s.village_id,
               'from_me_m', case when home is null then null
                                 else round(extensions.st_distance(home, s.location))::integer end)
             order by r.pickup_at)
        from public.rides r
        join public.ride_stops s on s.ride_id = r.id and s.seq = 1
       where r.driver_id = me and r.status = 'requested' and r.pickup_at > now()), '[]'::jsonb),
    'trip', (
      select jsonb_build_object(
               'ride_id', r.id, 'status', r.status, 'fare', r.fare, 'pickup_at', r.pickup_at,
               'booker_name', b.name, 'booker_phone', b.phone,
               'stops', (select jsonb_agg(jsonb_build_object(
                                  'seq', s.seq, 'label', s.label, 'village_id', s.village_id,
                                  'workers', s.workers, 'is_drop', s.is_drop, 'stop_at', s.stop_at,
                                  'ticked', s.ticked_at is not null,
                                  'waiting', case when s.is_drop then 0 else
                                    (select count(*) from public.ride_waiting w where w.ride_id = r.id) end,
                                  'lat', extensions.st_y(s.location::extensions.geometry),
                                  'lng', extensions.st_x(s.location::extensions.geometry))
                                order by s.seq)
                           from public.ride_stops s where s.ride_id = r.id))
        from public.rides r join public.profiles b on b.id = r.booked_by
       where r.id = trip),
    'earned_today', coalesce((select sum(fare) from public.rides
                               where driver_id = me and status = 'done'
                                 and (done_at at time zone 'Asia/Kolkata')::date = today), 0),
    'trips_today', (select count(*) from public.rides
                     where driver_id = me and status = 'done'
                       and (done_at at time zone 'Asia/Kolkata')::date = today));
end $$;

-- Ticking the pickup now also records attendance (see above).
create or replace function public.tick_stop(p_ride uuid, p_seq integer, p_ticked boolean default true)
returns text language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  r public.rides;
  left_open integer;
begin
  select * into r from public.rides where id = p_ride for update;
  if r.id is null or r.driver_id <> me then
    raise exception 'not your trip' using errcode = 'KM009';
  end if;
  if r.status not in ('accepted', 'started') then
    raise exception 'this trip is not running' using errcode = 'KM004';
  end if;
  update public.ride_stops
     set ticked_at = case when p_ticked then coalesce(ticked_at, now()) else null end
   where ride_id = p_ride and seq = p_seq;
  if not found then
    raise exception 'no such stop' using errcode = 'KM003';
  end if;

  -- Picking workers up counts as their attendance (screen 22 "Vehicle"),
  -- for the job's workers who said "I'm at pickup". Undo removes it again
  -- unless the farmer already confirmed attendance.
  if r.job_id is not null and not exists (select 1 from public.ride_stops
                                           where ride_id = p_ride and seq = p_seq and is_drop) then
    if p_ticked then
      insert into public.attendance (job_id, worker_id, method, check_in_at, check_in_location, marked_by, people)
      select r.job_id, w.worker_id, 'vehicle', now(),
             coalesce(l.location, (select location from public.ride_stops where ride_id = p_ride and seq = p_seq)),
             me, jr.group_size
        from public.ride_waiting w
        join public.job_responses jr on jr.job_id = r.job_id and jr.worker_id = w.worker_id and jr.status = 'accepted'
        left join public.ride_live l on l.ride_id = p_ride
       where w.ride_id = p_ride
      on conflict (job_id, worker_id) do nothing;
    else
      delete from public.attendance a
       where a.job_id = r.job_id and a.method = 'vehicle' and a.marked_by = me and a.confirmed_at is null
         and a.worker_id in (select worker_id from public.ride_waiting where ride_id = p_ride);
    end if;
  end if;

  select count(*) into left_open from public.ride_stops where ride_id = p_ride and ticked_at is null;
  if left_open = 0 then
    update public.rides set status = 'done', done_at = now(),
           started_at = coalesce(started_at, now()) where id = p_ride;
    return 'done';
  end if;
  if exists (select 1 from public.ride_stops where ride_id = p_ride and ticked_at is not null) then
    update public.rides set status = 'started', started_at = coalesce(started_at, now()) where id = p_ride;
    return 'started';
  end if;
  update public.rides set status = 'accepted', started_at = null where id = p_ride;
  return 'accepted';
end $$;

revoke execute on function public._ride_forget_position() from public, anon, authenticated;
revoke execute on function public._ride_viewer(public.rides, uuid) from public, anon, authenticated;
revoke execute on function public.ride_position(uuid, double precision, double precision, integer) from public, anon;
revoke execute on function public.ride_track(uuid) from public, anon;
revoke execute on function public.at_pickup(uuid) from public, anon;
grant execute on function public.ride_position(uuid, double precision, double precision, integer) to authenticated;
grant execute on function public.ride_track(uuid) to authenticated;
grant execute on function public.at_pickup(uuid) to authenticated;

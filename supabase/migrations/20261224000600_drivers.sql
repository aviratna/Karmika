-- Kaam Mitra · Phase 2 step 4: drivers (screen 13).
--
-- A driver signs up with one vehicle (type, seats, number, own rate per
-- km), goes online or offline, and sees bookings made to them (step 5
-- creates them): accept or say no, tick each pickup stop as workers get
-- in, and see today's earnings.
--
-- Privacy (BUILD_GUIDE section 8): going online does not read the
-- driver's location. Distances use the driver's home pin or village.
-- The booker's phone number is shown to the driver only after accepting.
-- All tables are read and changed only through the functions below.

create table public.vehicles (
  id           uuid primary key default gen_random_uuid(),
  driver_id    uuid not null unique references public.profiles (id) on delete cascade,
  type         text not null check (type in ('auto', 'pickup', 'trolley')),
  seats        integer not null check (seats between 1 and 60),
  number       text not null check (number ~ '^[A-Z]{2}[0-9]{1,2}[A-Z]{0,3}[0-9]{1,4}$'),
  rate_per_km  integer not null check (rate_per_km > 0),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create table public.driver_status (
  driver_id   uuid primary key references public.profiles (id) on delete cascade,
  online      boolean not null default false,
  changed_at  timestamptz not null default now()
);

create table public.rides (
  id            uuid primary key default gen_random_uuid(),
  booked_by     uuid not null references public.profiles (id) on delete cascade,
  job_id        uuid references public.jobs (id) on delete set null,
  driver_id     uuid not null references public.profiles (id) on delete cascade,
  vehicle_id    uuid not null references public.vehicles (id) on delete cascade,
  seats         integer not null check (seats > 0),
  fare          integer not null check (fare >= 0),
  distance_m    integer not null check (distance_m >= 0),
  pickup_at     timestamptz not null,
  status        text not null default 'requested'
                check (status in ('requested', 'accepted', 'started', 'done', 'declined', 'cancelled')),
  created_at    timestamptz not null default now(),
  accepted_at   timestamptz,
  started_at    timestamptz,
  done_at       timestamptz
);
create index rides_driver_idx on public.rides (driver_id, status, pickup_at);
create index rides_booker_idx on public.rides (booked_by, pickup_at);

-- Stops in order. The last one is the farm, where everyone gets down.
create table public.ride_stops (
  ride_id     uuid not null references public.rides (id) on delete cascade,
  seq         smallint not null check (seq >= 1),
  label       text not null default '' check (char_length(label) <= 80),
  village_id  text references public.villages (id),
  location    extensions.geography(point, 4326) not null,
  workers     integer not null default 0 check (workers >= 0),
  is_drop     boolean not null default false,
  stop_at     timestamptz,
  ticked_at   timestamptz,
  primary key (ride_id, seq)
);

alter table public.vehicles enable row level security;
alter table public.driver_status enable row level security;
alter table public.rides enable row level security;
alter table public.ride_stops enable row level security;
revoke all on public.vehicles, public.driver_status, public.rides, public.ride_stops
  from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- Sign up / change my vehicle. Adds the driver role.
-- ---------------------------------------------------------------------
create function public.save_vehicle(p_type text, p_seats integer, p_number text, p_rate integer)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  max_seats integer;
  num text := upper(regexp_replace(coalesce(p_number, ''), '[^A-Za-z0-9]', '', 'g'));
  v uuid;
begin
  perform public._require_not_blocked(me);
  max_seats := (public.setting('vehicle_seats') ->> p_type)::integer;
  if max_seats is null then
    raise exception 'unknown vehicle type %', p_type using errcode = 'KM003';
  end if;
  if p_seats is null or p_seats < 1 or p_seats > max_seats then
    raise exception 'seats must be 1 to %', max_seats using errcode = 'KM003';
  end if;
  if p_rate is null or p_rate < public.setting_int('fare_per_km_min')
     or p_rate > public.setting_int('fare_per_km_max') then
    raise exception 'rate per km outside limits' using errcode = 'KM003';
  end if;
  if num !~ '^[A-Z]{2}[0-9]{1,2}[A-Z]{0,3}[0-9]{1,4}$' then
    raise exception 'vehicle number looks wrong' using errcode = 'KM003';
  end if;
  insert into public.vehicles (driver_id, type, seats, number, rate_per_km)
  values (me, p_type, p_seats, num, p_rate)
  on conflict (driver_id) do update
    set type = excluded.type, seats = excluded.seats, number = excluded.number,
        rate_per_km = excluded.rate_per_km, updated_at = now()
  returning id into v;
  update public.profiles set roles = array_append(roles, 'driver')
   where id = me and not ('driver' = any (roles));
  return v;
end $$;

create function public.set_driver_online(p_online boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare me uuid := public._me();
begin
  if not exists (select 1 from public.vehicles where driver_id = me) then
    raise exception 'add your vehicle first' using errcode = 'KM010';
  end if;
  if p_online then
    perform public._require_not_blocked(me);
  end if;
  insert into public.driver_status (driver_id, online, changed_at) values (me, coalesce(p_online, false), now())
  on conflict (driver_id) do update set online = excluded.online, changed_at = now();
end $$;

-- ---------------------------------------------------------------------
-- Everything the driver's screen shows, in one read.
-- ---------------------------------------------------------------------
create function public.driver_home() returns jsonb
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

-- ---------------------------------------------------------------------
-- A booking made to me: accept or say no.
-- ---------------------------------------------------------------------
create function public.answer_ride(p_ride uuid, p_accept boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public._me();
  r public.rides;
begin
  select * into r from public.rides where id = p_ride for update;
  if r.id is null or r.driver_id <> me then
    raise exception 'not your booking' using errcode = 'KM009';
  end if;
  if r.status <> 'requested' or r.pickup_at <= now() then
    raise exception 'this booking is no longer open' using errcode = 'KM004';
  end if;
  if p_accept then
    perform public._require_not_blocked(me);
    update public.rides set status = 'accepted', accepted_at = now() where id = p_ride;
  else
    update public.rides set status = 'declined' where id = p_ride;
  end if;
end $$;

-- Tick (or untick a mistake) a stop as workers get in. Ticking the farm
-- stop ends the trip.
create function public.tick_stop(p_ride uuid, p_seq integer, p_ticked boolean default true)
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

revoke execute on function public.save_vehicle(text, integer, text, integer) from public, anon;
revoke execute on function public.set_driver_online(boolean) from public, anon;
revoke execute on function public.driver_home() from public, anon;
revoke execute on function public.answer_ride(uuid, boolean) from public, anon;
revoke execute on function public.tick_stop(uuid, integer, boolean) from public, anon;
grant execute on function public.save_vehicle(text, integer, text, integer) to authenticated;
grant execute on function public.set_driver_online(boolean) to authenticated;
grant execute on function public.driver_home() to authenticated;
grant execute on function public.answer_ride(uuid, boolean) to authenticated;
grant execute on function public.tick_stop(uuid, integer, boolean) to authenticated;

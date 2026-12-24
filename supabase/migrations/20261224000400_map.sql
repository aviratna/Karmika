-- Kaam Mitra · Phase 2: the map (screen 8).
--
-- Privacy (BUILD_GUIDE section 8): the map is centred on the person's own
-- village (or home pin), not on a live GPS reading. Workers are shown only
-- as a count per village, never by name or home. A job is shown near its
-- farm, snapped to a grid of about 500 m, so the exact farm is not given
-- away before someone accepts.

-- Where the map starts: the person's home pin, else their village.
create function public.map_center() returns table (lat double precision, lng double precision)
language sql stable security definer set search_path = '' as $$
  select extensions.st_y(c::extensions.geometry), extensions.st_x(c::extensions.geometry)
    from (select coalesce(p.home_location, v.location) as c
            from public.profiles p left join public.villages v on v.id = p.village_id
           where p.id = auth.uid()) x
   where c is not null
$$;

-- About 500 m grid, so a pin does not point at one farm.
create function public._snap(g extensions.geography) returns extensions.geography
language sql immutable set search_path = '' as $$
  select extensions.st_setsrid(extensions.st_makepoint(
           round(extensions.st_x(g::extensions.geometry) / 0.005) * 0.005,
           round(extensions.st_y(g::extensions.geometry) / 0.005) * 0.005), 4326)::extensions.geography
$$;

create function public._map_radius_ok(p_km integer) returns void
language plpgsql stable set search_path = '' as $$
begin
  if not public.setting_bool('feature_map') then
    raise exception 'the map is switched off' using errcode = 'KM010';
  end if;
  if p_km is null or not (public.setting('map_radius_km') @> to_jsonb(p_km)) then
    raise exception 'distance % km not allowed', p_km using errcode = 'KM003';
  end if;
end $$;

-- Open jobs within p_km of my village (orange pins).
create function public.map_jobs(p_km integer, p_work_type text default null) returns table (
  job_id uuid, work_type_id text, work_title text, rate integer, starts_at timestamptz,
  places_left integer, lat double precision, lng double precision, distance_m integer)
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := public._me();
  home extensions.geography;
begin
  perform public._map_radius_ok(p_km);
  select coalesce(p.home_location, v.location) into home
    from public.profiles p left join public.villages v on v.id = p.village_id where p.id = me;
  if home is null then
    return;
  end if;
  return query
  select j.id, j.work_type_id, j.work_title, j.rate, j.starts_at,
         greatest(j.workers_needed - public._taken(j.id), 0),
         extensions.st_y(public._snap(pl.location)::extensions.geometry),
         extensions.st_x(public._snap(pl.location)::extensions.geometry),
         round(extensions.st_distance(home, pl.location))::integer
    from public.jobs j
    join public.places pl on pl.id = j.place_id
   where j.status = 'open' and j.starts_at > now() and j.employer_id <> me
     and (p_work_type is null or j.work_type_id = p_work_type)
     and extensions.st_dwithin(home, pl.location, p_km * 1000)
   order by 9
   limit 200;
end $$;

-- Workers within p_km of my village, as a count per village (green pins).
-- Counts people who said they do this work, or who chose no work types.
create function public.map_workers(p_km integer, p_work_type text default null) returns table (
  village_id text, workers integer, lat double precision, lng double precision, distance_m integer)
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := public._me();
  home extensions.geography;
begin
  perform public._map_radius_ok(p_km);
  select coalesce(p.home_location, v.location) into home
    from public.profiles p left join public.villages v on v.id = p.village_id where p.id = me;
  if home is null then
    return;
  end if;
  return query
  select v.id, count(*)::integer,
         extensions.st_y(v.location::extensions.geometry), extensions.st_x(v.location::extensions.geometry),
         round(extensions.st_distance(home, v.location))::integer
    from public.profiles p
    join public.villages v on v.id = p.village_id
   where p.id <> me and 'worker' = any (p.roles)
     and (p.blocked_until is null or p.blocked_until < now())
     and v.location is not null
     and extensions.st_dwithin(home, v.location, p_km * 1000)
     and (p_work_type is null
          or not exists (select 1 from public.worker_work_types w where w.user_id = p.id)
          or exists (select 1 from public.worker_work_types w where w.user_id = p.id and w.work_type_id = p_work_type))
   group by v.id, v.location
   order by 5
   limit 200;
end $$;

-- The map is ready: switch it on (admins can switch it off).
update public.settings set value = 'true'::jsonb, description = 'Show the map (Phase 2)'
 where key = 'feature_map';

revoke execute on function public._snap(extensions.geography) from public, anon, authenticated;
revoke execute on function public._map_radius_ok(integer) from public, anon, authenticated;
revoke execute on function public.map_center() from public, anon;
revoke execute on function public.map_jobs(integer, text) from public, anon;
revoke execute on function public.map_workers(integer, text) from public, anon;
grant execute on function public.map_center() to authenticated;
grant execute on function public.map_jobs(integer, text) to authenticated;
grant execute on function public.map_workers(integer, text) to authenticated;

-- Kaam Mitra · Phase 2 step 7: vehicles on the map, and vehicles switched on.
--
-- Privacy: online vehicles are shown only as a count per village and
-- type (at the driver's village, never a live position or a name).

create function public.map_vehicles(p_km integer, p_type text default null) returns table (
  village_id text, vehicle_type text, vehicles integer, lat double precision, lng double precision,
  distance_m integer)
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := public._me();
  home extensions.geography;
begin
  perform public._map_radius_ok(p_km);
  if not public.setting_bool('feature_vehicles') then
    raise exception 'vehicles are switched off' using errcode = 'KM010';
  end if;
  select coalesce(p.home_location, v.location) into home
    from public.profiles p left join public.villages v on v.id = p.village_id where p.id = me;
  if home is null then
    return;
  end if;
  return query
  select vl.id, ve.type, count(*)::integer,
         extensions.st_y(vl.location::extensions.geometry), extensions.st_x(vl.location::extensions.geometry),
         round(extensions.st_distance(home, vl.location))::integer
    from public.vehicles ve
    join public.driver_status ds on ds.driver_id = ve.driver_id and ds.online
    join public.profiles p on p.id = ve.driver_id
    join public.villages vl on vl.id = p.village_id
   where p.id <> me and (p.blocked_until is null or p.blocked_until < now())
     and (p_type is null or ve.type = p_type)
     and vl.location is not null
     and extensions.st_dwithin(home, vl.location, p_km * 1000)
   group by vl.id, vl.location, ve.type
   order by 6
   limit 200;
end $$;

revoke execute on function public.map_vehicles(integer, text) from public, anon;
grant execute on function public.map_vehicles(integer, text) to authenticated;

-- Vehicles are ready (Phase 2 steps 4 to 6): switch them on. Admins can
-- switch them off again in the settings.
update public.settings set value = 'true'::jsonb,
       description = 'Vehicles: booking, drivers, tracking (Phase 2)'
 where key = 'feature_vehicles';

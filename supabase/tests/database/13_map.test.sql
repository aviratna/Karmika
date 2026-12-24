-- Phase 2: the map. Jobs near my village (snapped), workers as counts.
begin;
select plan(12);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000df0', '919800001300'),
  ('00000000-0000-0000-0000-000000000da1', '919800001301'),
  ('00000000-0000-0000-0000-000000000da2', '919800001302');
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2)
 where id::text like '00000000-0000-0000-0000-000000000d%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-000000000de0', '00000000-0000-0000-0000-000000000df0', 'v1',
   extensions.st_geogfromtext('POINT(78.1312 20.3913)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;

select is((select value from public.settings where key = 'feature_map'), 'true'::jsonb, 'the map is switched on');

select pg_temp.act_as('00000000-0000-0000-0000-000000000df0');
select public.post_job('cotton', 3, now() + interval '1 day', 400, '00000000-0000-0000-0000-000000000de0');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000da1');
select is((select round(lat::numeric, 3)::text || ',' || round(lng::numeric, 3)::text from public.map_center()),
  '20.390,78.130', 'the map starts at my village');
select throws_ok('select * from public.map_jobs(7)', 'KM003', null, 'only the distances in map_radius_km');
select is((select count(*)::int from public.map_jobs(2)), 1, 'a job within 2 km shows');
select is((select count(*)::int from public.map_jobs(2, 'spray')), 0, 'the work-type filter works');
select is((select round(lat::numeric, 4)::text || ',' || round(lng::numeric, 4)::text from public.map_jobs(2)),
  '20.3900,78.1300', 'the job pin is snapped (about 500 m), not the exact farm');
select is((select places_left from public.map_jobs(2)), 3, 'the pin knows how many places are left');
reset role;

-- Two workers in v1 (a1 and a2 are workers by default); the asker is not counted.
select pg_temp.act_as('00000000-0000-0000-0000-000000000df0');
select is((select workers from public.map_workers(5) where village_id = 'v1'), 2,
  'workers are a count per village, without me');
select ok(not exists (select 1 from information_schema.columns
                       where table_name = 'map_workers' and column_name in ('name', 'phone')),
  'no names or phone numbers on the map');
reset role;

-- Vehicles: a count per village and type, only for online drivers.
select pg_temp.act_as('00000000-0000-0000-0000-000000000da2');
select public.save_vehicle('auto', 4, 'MH32AB1234', 15);
select public.set_driver_online(true);
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000df0');
select is((select vehicles from public.map_vehicles(5) where vehicle_type = 'auto'), 1, 'online vehicles show as a count');
select is((select count(*)::int from public.map_vehicles(5, 'trolley')), 0, 'the vehicle-type filter works');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000da2');
select public.set_driver_online(false);
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000df0');
select is((select count(*)::int from public.map_vehicles(5)), 0, 'offline vehicles are not shown');
reset role;

select * from finish();
rollback;

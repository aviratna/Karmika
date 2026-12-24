-- Phase 2 step 5: book a vehicle for a job's workers.
begin;
select plan(17);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000f01', '919800001501'),  -- farmer
  ('00000000-0000-0000-0000-000000000f02', '919800001502'),  -- driver (pickup)
  ('00000000-0000-0000-0000-000000000f03', '919800001503'),  -- worker
  ('00000000-0000-0000-0000-000000000f04', '919800001504');  -- stranger
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'F' || right(id::text, 1)
 where id::text like '00000000-0000-0000-0000-000000000f0%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-00000000f0a0', '00000000-0000-0000-0000-000000000f01', 'v1',
   extensions.st_geogfromtext('POINT(78.160 20.390)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (job uuid, ride uuid);
grant all on t to authenticated;

select pg_temp.act_as('00000000-0000-0000-0000-000000000f02');
select public.save_vehicle('pickup', 10, 'MH32AB1234', 15);
select public.set_driver_online(true);
reset role;

-- Vehicles are switched on since step 7; check the switch still works.
update public.settings set value = 'false' where key = 'feature_vehicles';
select pg_temp.act_as('00000000-0000-0000-0000-000000000f01');
insert into t (job) select public.post_job('cotton', 6, now() + interval '1 day', 400,
                                            '00000000-0000-0000-0000-00000000f0a0');
select throws_ok($$select * from public.ride_drivers((select job from t), 'pickup', 'v1')$$, 'KM010', null,
  'booking waits for the vehicles switch');
reset role;
update public.settings set value = 'true' where key = 'feature_vehicles';

select pg_temp.act_as('00000000-0000-0000-0000-000000000f04');
select throws_ok($$select * from public.ride_drivers((select job from t), 'pickup', 'v1')$$, 'KM009', null,
  'only the job owner books');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000f01');
select is((select count(*)::int from public.ride_drivers((select job from t), 'pickup', 'v1')), 1,
  'the online pickup driver nearby is listed');
select is((select count(*)::int from public.ride_drivers((select job from t), 'auto', 'v1')), 0,
  'only the chosen vehicle type');
select is((select fare from public.ride_drivers((select job from t), 'pickup', 'v1')),
  greatest(100, round(15 * extensions.st_distance(extensions.st_geogfromtext('POINT(78.130 20.390)'),
                                                  extensions.st_geogfromtext('POINT(78.160 20.390)')) * 1.3 / 1000)::int),
  'fare = road km x the driver''s own rate');
select ok((select minutes_away from public.ride_drivers((select job from t), 'pickup', 'v1')) >= 2, 'minutes away');
update t set ride = public.book_ride((select job from t), '00000000-0000-0000-0000-000000000f02', 'pickup', 'v1', 'Bus stand');
select is((select transport_provided from public.jobs where id = (select job from t)), true, 'the job now has transport');
select throws_ok($$select public.book_ride((select job from t), '00000000-0000-0000-0000-000000000f02', 'pickup', 'v1')$$,
  'KM004', null, 'one booking at a time per job');
select is((select status from public.job_ride((select job from t))), 'requested', 'the farmer sees it waiting');
select is((select driver_phone from public.job_ride((select job from t))), null, 'no driver number before accepting');
reset role;

-- A worker on the job.
select pg_temp.act_as('00000000-0000-0000-0000-000000000f03');
select public.accept_job((select job from t));
select is((select count(*)::int from public.job_ride((select job from t))), 0, 'workers see nothing until the driver accepts');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000f02');
select is((select (public.driver_home() -> 'offers' -> 0 ->> 'from_label')), 'Bus stand', 'the driver gets the booking');
select public.answer_ride((select ride from t), true);
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000f03');
select is((select pickup_label || ' ' || vehicle_number from public.job_ride((select job from t))), 'Bus stand MH32AB1234',
  'workers see the pickup place and vehicle');
select is((select fare from public.job_ride((select job from t))), null, 'workers do not see the fare');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000f04');
select is((select count(*)::int from public.job_ride((select job from t))), 0, 'others see nothing');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000f01');
select is((select driver_phone from public.job_ride((select job from t))), '+919800001502', 'the farmer can call the driver');
select public.cancel_ride((select ride from t));
select is((select status from public.job_ride((select job from t))), 'cancelled', 'the farmer can cancel');
reset role;

select * from finish();
rollback;

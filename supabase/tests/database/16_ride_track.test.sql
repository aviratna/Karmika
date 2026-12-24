-- Phase 2 step 6: live vehicle position, "I'm at pickup", vehicle attendance.
begin;
select plan(16);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000a61', '919800001601'),  -- farmer
  ('00000000-0000-0000-0000-000000000a62', '919800001602'),  -- driver
  ('00000000-0000-0000-0000-000000000a63', '919800001603'),  -- worker who waits
  ('00000000-0000-0000-0000-000000000a64', '919800001604'),  -- worker who does not
  ('00000000-0000-0000-0000-000000000a65', '919800001605');  -- stranger
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'T' || right(id::text, 1)
 where id::text like '00000000-0000-0000-0000-000000000a6%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-00000000a6a0', '00000000-0000-0000-0000-000000000a61', 'v1',
   extensions.st_geogfromtext('POINT(78.160 20.390)'));
update public.settings set value = 'true' where key = 'feature_vehicles';

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (job uuid, ride uuid);
grant all on t to authenticated;

select pg_temp.act_as('00000000-0000-0000-0000-000000000a62');
select public.save_vehicle('pickup', 10, 'MH32AB1234', 15);
select public.set_driver_online(true);
reset role;

-- Work starts in 70 minutes: pickup in 40, so positions are shared already.
select pg_temp.act_as('00000000-0000-0000-0000-000000000a61');
insert into t (job) select public.post_job('cotton', 4, now() + interval '70 minutes', 400,
                                            '00000000-0000-0000-0000-00000000a6a0');
update t set ride = public.book_ride((select job from t), '00000000-0000-0000-0000-000000000a62', 'pickup', 'v1');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000a63');
select public.accept_job((select job from t));
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000a64');
select public.accept_job((select job from t));
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000a62');
select is(public.ride_position((select ride from t), 20.39, 78.12), false, 'no position is kept before the driver accepts');
select public.answer_ride((select ride from t), true);
select is(public.ride_position((select ride from t), 20.39, 78.12), true, 'the driver''s position is kept during the trip');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000a63');
select ok((public.ride_track((select job from t)) ->> 'minutes')::int >= 2, 'the worker sees minutes away');
select ok((public.ride_track((select job from t)) ->> 'distance_m')::int between 900 and 1200, 'and the distance to the pickup');
select is(public.ride_track((select job from t)) ->> 'driver_phone', '+919800001602', 'and can call the driver');
select lives_ok($$select public.at_pickup((select ride from t))$$, '"I''m at pickup"');
select is((public.ride_track((select job from t)) ->> 'i_am_waiting')::boolean, true, 'the button remembers');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000a65');
select is(public.ride_track((select job from t)), null, 'others cannot track the vehicle');
select throws_ok($$select public.at_pickup((select ride from t))$$, 'KM009', null, 'others cannot say they are waiting');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000a62');
select is((public.driver_home() -> 'trip' -> 'stops' -> 0 ->> 'waiting')::int, 1, 'the driver sees 1 waiting at the pickup');
select public.tick_stop((select ride from t), 1);
reset role;

select is((select method::text from public.attendance where job_id = (select job from t)
            and worker_id = '00000000-0000-0000-0000-000000000a63'), 'vehicle', 'the pickup tick is attendance for the waiting worker');
select is((select count(*)::int from public.attendance where job_id = (select job from t)
            and worker_id = '00000000-0000-0000-0000-000000000a64'), 0, 'not for a worker who did not say so');

select pg_temp.act_as('00000000-0000-0000-0000-000000000a62');
select public.tick_stop((select ride from t), 1, false);
reset role;
select is((select count(*)::int from public.attendance where job_id = (select job from t)), 0, 'undoing the tick undoes it');

select pg_temp.act_as('00000000-0000-0000-0000-000000000a62');
select public.tick_stop((select ride from t), 1);
select public.tick_stop((select ride from t), 2);
reset role;
select is((select count(*)::int from public.ride_live where ride_id = (select ride from t)), 0,
  'the position is deleted when the trip ends');
select pg_temp.act_as('00000000-0000-0000-0000-000000000a62');
select is(public.ride_position((select ride from t), 20.39, 78.12), false, 'and no more is kept');
reset role;
select is((select count(*)::int from public.attendance where job_id = (select job from t)), 1, 'attendance stays after the trip');

select * from finish();
rollback;

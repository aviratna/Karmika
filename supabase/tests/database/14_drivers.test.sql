-- Phase 2 step 4: drivers. Sign up, online, answer a booking, tick stops.
begin;
select plan(20);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000e01', '919800001401'),  -- driver
  ('00000000-0000-0000-0000-000000000e02', '919800001402'),  -- farmer who books
  ('00000000-0000-0000-0000-000000000e03', '919800001403');  -- another driver
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'D' || right(id::text, 1)
 where id::text like '00000000-0000-0000-0000-000000000e0%';

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;

select pg_temp.act_as('00000000-0000-0000-0000-000000000e01');
select throws_ok($$select public.set_driver_online(true)$$, 'KM010', null, 'a vehicle comes first');
select throws_ok($$select public.save_vehicle('bus', 4, 'MH32AB1234', 15)$$, 'KM003', null, 'only auto, pickup or trolley');
select throws_ok($$select public.save_vehicle('auto', 9, 'MH32AB1234', 15)$$, 'KM003', null, 'an auto has at most 4 seats');
select throws_ok($$select public.save_vehicle('pickup', 10, 'MH32AB1234', 99)$$, 'KM003', null, 'rate per km within limits');
select throws_ok($$select public.save_vehicle('pickup', 10, '12345', 15)$$, 'KM003', null, 'the vehicle number is checked');
select lives_ok($$select public.save_vehicle('pickup', 10, 'mh 32 ab 1234', 15)$$, 'sign up as a driver');
select is((public.driver_home() -> 'vehicle' ->> 'number'), 'MH32AB1234', 'the number is tidied');
select ok((select 'driver' = any (roles) from public.profiles where id = auth.uid()), 'the driver role is added');
select lives_ok($$select public.save_vehicle('pickup', 8, 'MH32AB1234', 18)$$, 'the vehicle can be changed');
select lives_ok($$select public.set_driver_online(true)$$, 'go online');
select is((public.driver_home() ->> 'online')::boolean, true, 'shows online');
reset role;

-- A booking to this driver (step 5 makes these through the app).
insert into public.rides (id, booked_by, driver_id, vehicle_id, seats, fare, distance_m, pickup_at)
select '00000000-0000-0000-0000-00000000e100', '00000000-0000-0000-0000-000000000e02',
       '00000000-0000-0000-0000-000000000e01', id, 6, 300, 4000, now() + interval '1 day'
  from public.vehicles where driver_id = '00000000-0000-0000-0000-000000000e01';
insert into public.ride_stops (ride_id, seq, label, village_id, location, workers, is_drop) values
  ('00000000-0000-0000-0000-00000000e100', 1, 'Bus stop', 'v1', extensions.st_geogfromtext('POINT(78.140 20.390)'), 4, false),
  ('00000000-0000-0000-0000-00000000e100', 2, 'Temple', 'v1', extensions.st_geogfromtext('POINT(78.150 20.390)'), 2, false),
  ('00000000-0000-0000-0000-00000000e100', 3, 'Farm', null, extensions.st_geogfromtext('POINT(78.160 20.390)'), 0, true);

select pg_temp.act_as('00000000-0000-0000-0000-000000000e01');
select is(jsonb_array_length(public.driver_home() -> 'offers'), 1, 'the booking shows as an offer');
select ok((public.driver_home() -> 'offers' -> 0 ->> 'from_me_m')::int between 900 and 1200, 'how far the pickup is from me');
select is(public.driver_home() -> 'trip', 'null'::jsonb, 'no trip before accepting, so no phone number');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000e03');
select throws_ok($$select public.answer_ride('00000000-0000-0000-0000-00000000e100', true)$$, 'KM009', null,
  'another driver cannot take it');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000e01');
select public.answer_ride('00000000-0000-0000-0000-00000000e100', true);
select is(public.driver_home() -> 'trip' ->> 'booker_phone', '+919800001402', 'after accepting the driver can call the farmer');
select is(public.tick_stop('00000000-0000-0000-0000-00000000e100', 1), 'started', 'first stop ticked: trip started');
select is(public.tick_stop('00000000-0000-0000-0000-00000000e100', 1, false), 'accepted', 'a mistaken tick can be undone');
select public.tick_stop('00000000-0000-0000-0000-00000000e100', 1);
select public.tick_stop('00000000-0000-0000-0000-00000000e100', 2);
select is(public.tick_stop('00000000-0000-0000-0000-00000000e100', 3), 'done', 'reaching the farm ends the trip');
select is((public.driver_home() ->> 'earned_today')::int * 10 + (public.driver_home() ->> 'trips_today')::int, 3001,
  'today: ₹300 earned, 1 trip');
reset role;

select * from finish();
rollback;

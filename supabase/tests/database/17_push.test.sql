-- Phase 1 step 8: phone alerts go in the outbox for the right people.
begin;
select plan(14);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000b71', '919800001701'),  -- farmer
  ('00000000-0000-0000-0000-000000000b72', '919800001702'),  -- worker nearby, cotton
  ('00000000-0000-0000-0000-000000000b73', '919800001703'),  -- worker nearby, other work only
  ('00000000-0000-0000-0000-000000000b74', '919800001704'),  -- worker far away
  ('00000000-0000-0000-0000-000000000b75', '919800001705');  -- worker nearby, no phone token
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.villages set location = extensions.st_geogfromtext('POINT(79.500 21.500)') where id = 'v2';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 1), language = 'hi'
 where id::text like '00000000-0000-0000-0000-000000000b7%';
update public.profiles set village_id = 'v2' where id = '00000000-0000-0000-0000-000000000b74';
insert into public.worker_work_types values
  ('00000000-0000-0000-0000-000000000b72', 'cotton'),
  ('00000000-0000-0000-0000-000000000b73', 'tractor');
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-00000000b7a0', '00000000-0000-0000-0000-000000000b71', 'v1',
   extensions.st_geogfromtext('POINT(78.160 20.390)'));
update public.settings set value = 'true' where key = 'feature_bidding';
-- Never quiet in this test, whatever the clock says.
update public.settings set value = '0' where key in ('push_quiet_from_hour', 'push_quiet_to_hour');

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create function pg_temp.alerts(who text, k text) returns int language sql as $$
  select count(*)::int from public.notifications where user_id = who::uuid and kind = k
$$;
create temp table t (job uuid);
grant all on t to authenticated;

-- Phones register (one token is moved to another person: a shared phone).
select pg_temp.act_as('00000000-0000-0000-0000-000000000b71');
select public.save_push_token('token-farmer-xxxxxxxxxxxxxxxx');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000b72');
select public.save_push_token('token-worker2-xxxxxxxxxxxxxxx');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000b73');
select public.save_push_token('token-worker3-xxxxxxxxxxxxxxx');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000b74');
select public.save_push_token('token-worker4-xxxxxxxxxxxxxxx');
select public.save_push_token('token-shared-xxxxxxxxxxxxxxxx');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000b73');
select public.save_push_token('token-shared-xxxxxxxxxxxxxxxx');
reset role;
select is((select user_id::text from public.push_tokens where token = 'token-shared-xxxxxxxxxxxxxxxx'),
          '00000000-0000-0000-0000-000000000b73', 'a shared phone''s token moves to who logged in last');

select pg_temp.act_as('00000000-0000-0000-0000-000000000b71');
insert into t select public.post_job('cotton', 4, now() + interval '1 day', 400,
                                      '00000000-0000-0000-0000-00000000b7a0');
select public.set_job_bidding((select job from t), true, '3h');
reset role;
select is(pg_temp.alerts('00000000-0000-0000-0000-000000000b72', 'new_job'), 1, 'a nearby worker for this work is told');
select is(pg_temp.alerts('00000000-0000-0000-0000-000000000b73', 'new_job'), 0, 'not a worker who chose other work');
select is(pg_temp.alerts('00000000-0000-0000-0000-000000000b74', 'new_job'), 0, 'not a worker far away');
select is(pg_temp.alerts('00000000-0000-0000-0000-000000000b75', 'new_job'), 0, 'not a worker without alerts on');
select is(pg_temp.alerts('00000000-0000-0000-0000-000000000b71', 'new_job'), 0, 'not the farmer');

select pg_temp.act_as('00000000-0000-0000-0000-000000000b72');
select public.place_bid((select job from t), 450);
reset role;
select is(pg_temp.alerts('00000000-0000-0000-0000-000000000b71', 'new_bid'), 1, 'the farmer is told about a bid');
select pg_temp.act_as('00000000-0000-0000-0000-000000000b71');
select public.accept_bid((select job from t), '00000000-0000-0000-0000-000000000b72');
reset role;
select is(pg_temp.alerts('00000000-0000-0000-0000-000000000b72', 'bid_accepted'), 1, 'the worker is told the bid was taken');
select is(pg_temp.alerts('00000000-0000-0000-0000-000000000b71', 'worker_coming'), 0, 'the farmer is not told about their own choice');

-- The sending function's queue: names in the person's language, quiet hours.
select is((select count(*)::int from jsonb_array_elements(public.push_take(100)) e
            where e ->> 'lang' = 'hi' and e -> 'params' ->> 'work' <> '' and jsonb_array_length(e -> 'tokens') = 1),
          (select count(*)::int from public.notifications where user_id::text like '00000000-0000-0000-0000-000000000b7%'),
          'every alert goes out once, in Hindi, with the work name and the phone');
select is(jsonb_array_length(public.push_take(100)), 0, 'nothing is sent twice');

update public.settings set value = '0' where key = 'push_quiet_from_hour';
update public.settings set value = '24' where key = 'push_quiet_to_hour';
select pg_temp.act_as('00000000-0000-0000-0000-000000000b72');
select public.cancel_my_place((select job from t), 'other_work');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000b71');
select public.change_job_rate((select job from t), 500);
reset role;
select is((select count(*)::int from jsonb_array_elements(public.push_take(100)) e where e ->> 'kind' = 'worker_cancelled'), 1,
          'in quiet hours a cancellation still goes out');
select is((select count(*)::int from public.notifications where kind = 'pay_raised' and sent_at is null), 1,
          'but "pay raised" waits for the morning');

select pg_temp.act_as('00000000-0000-0000-0000-000000000b72');
select public.forget_push_token('token-worker2-xxxxxxxxxxxxxxx');
reset role;
select is((select count(*)::int from public.push_tokens where user_id = '00000000-0000-0000-0000-000000000b72'), 0,
          'log-out forgets the phone');

select * from finish();
rollback;

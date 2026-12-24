-- Phase 2: pay changes, bids with a time limit, "pay raised" priority.
begin;
select plan(24);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000cf0', '919800001200'),
  ('00000000-0000-0000-0000-000000000ca1', '919800001201'),
  ('00000000-0000-0000-0000-000000000ca2', '919800001202'),
  ('00000000-0000-0000-0000-000000000ca3', '919800001203');
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2)
 where id::text like '00000000-0000-0000-0000-000000000c%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-000000000ce0', '00000000-0000-0000-0000-000000000cf0', 'v1',
   extensions.st_geogfromtext('POINT(78.1310 20.3910)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

select is((select value from public.settings where key = 'bid_min_pct'), '70'::jsonb, 'bid limits are settings');

select pg_temp.act_as('00000000-0000-0000-0000-000000000cf0');
insert into t values ('job', public.post_job('cotton', 2, now() + interval '2 days', 400,
  '00000000-0000-0000-0000-000000000ce0'));
insert into t values ('early', public.post_job('spray', 2, now() + interval '2 hours', 450,
  '00000000-0000-0000-0000-000000000ce0'));
reset role;

-- Bidding is a feature switch (on since Phase 2).
select is((select value from public.settings where key = 'feature_bidding'), 'true'::jsonb, 'bidding is switched on');
update public.settings set value = 'false' where key = 'feature_bidding';
select pg_temp.act_as('00000000-0000-0000-0000-000000000cf0');
select throws_ok(format('select public.set_job_bidding(%L, true, %L)', (select v from t where k = 'job'), '3h'),
  'KM010', null, 'bids cannot be allowed while feature_bidding is off');
reset role;
update public.settings set value = 'true' where key = 'feature_bidding';

select pg_temp.act_as('00000000-0000-0000-0000-000000000ca1');
select throws_ok(format('select public.place_bid(%L, 450)', (select v from t where k = 'job')),
  'KM010', null, 'no bids before the farmer allows them');
select throws_ok(format('select public.set_job_bidding(%L, true, %L)', (select v from t where k = 'job'), '3h'),
  'KM009', null, 'only the farmer allows bids');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000cf0');
select throws_ok(format('select public.set_job_bidding(%L, true, %L)', (select v from t where k = 'job'), '2h'),
  'KM003', null, 'only the time limits in bid_limits');
select ok(abs(extract(epoch from public.set_job_bidding((select v::uuid from t where k = 'job'), true, '3h')
              - (now() + interval '3 hours'))) < 2, '3 hours: bids close in 3 hours');
select is(public.set_job_bidding((select v::uuid from t where k = 'early'), true, '6h'),
  (select starts_at from public.jobs where id = (select v::uuid from t where k = 'early')),
  'bids close no later than the work starts');
select ok((select extract(hour from public.set_job_bidding((select v::uuid from t where k = 'job'), true, 'next_morning')
                   at time zone 'Asia/Kolkata') = 7), 'until next morning: 7 AM India time');
select public.set_job_bidding((select v::uuid from t where k = 'job'), true, '3h');
reset role;

-- Workers bid.
select pg_temp.act_as('00000000-0000-0000-0000-000000000ca1');
select is((select bid_closes_at is not null from public.jobs_near_me() where job_id = (select v::uuid from t where k = 'job')),
  true, 'the worker sees that bids are open');
select throws_ok(format('select public.place_bid(%L, 250)', (select v from t where k = 'job')),
  'KM003', null, 'a bid below bid_min_pct of the rate is refused');
select throws_ok(format('select public.place_bid(%L, 900)', (select v from t where k = 'job')),
  'KM003', null, 'a bid above bid_max_pct of the rate is refused');
select lives_ok(format('select public.place_bid(%L, 450)', (select v from t where k = 'job')), 'worker 1 asks 450');
select is((select my_bid from public.jobs_near_me() where job_id = (select v::uuid from t where k = 'job')), 450,
  'the worker sees their own bid');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000ca2');
select public.place_bid((select v::uuid from t where k = 'job'), 425);
reset role;

-- Farmer picks.
select pg_temp.act_as('00000000-0000-0000-0000-000000000cf0');
select is((select count(*)::int from public.job_workers((select v::uuid from t where k = 'job')) where status = 'bid'), 2,
  'the farmer sees both bids');
select public.accept_bid((select v::uuid from t where k = 'job'), '00000000-0000-0000-0000-000000000ca1');
select public.reject_bid((select v::uuid from t where k = 'job'), '00000000-0000-0000-0000-000000000ca2');
reset role;
select is((select agreed_rate from public.job_responses where worker_id = '00000000-0000-0000-0000-000000000ca1'), 450,
  'an accepted bid: the worker comes at their asked rate');
select is((select status::text from public.job_responses where worker_id = '00000000-0000-0000-0000-000000000ca2'), 'rejected',
  'a rejected bid is closed');
select pg_temp.act_as('00000000-0000-0000-0000-000000000ca2');
select ok(exists (select 1 from public.jobs_near_me() where job_id = (select v::uuid from t where k = 'job')),
  'after a rejected bid the worker can still accept the posted rate');
reset role;

-- Time limit passes: open bids close.
select pg_temp.act_as('00000000-0000-0000-0000-000000000ca3');
select public.place_bid((select v::uuid from t where k = 'job'), 400);
reset role;
update public.jobs set bid_closes_at = now() - interval '1 minute' where id = (select v::uuid from t where k = 'job');
select is(public.close_expired_bids(), 1, 'bids still open at the time limit are closed');
select pg_temp.act_as('00000000-0000-0000-0000-000000000ca3');
select throws_ok(format('select public.place_bid(%L, 425)', (select v from t where k = 'job')),
  'KM010', null, 'no bids after the time limit');
-- Worker 3 says No; then the pay is raised.
select public.decline_job((select v::uuid from t where k = 'early'));
select ok(not exists (select 1 from public.jobs_near_me() where job_id = (select v::uuid from t where k = 'early')),
  '"No" hides the job');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000cf0');
select public.change_job_rate((select v::uuid from t where k = 'job'), 425);
select public.change_job_rate((select v::uuid from t where k = 'early'), 500);
reset role;
select is((select agreed_rate from public.job_responses where worker_id = '00000000-0000-0000-0000-000000000ca1'), 450,
  'raising the pay below an accepted bid keeps the worker''s own rate');

select pg_temp.act_as('00000000-0000-0000-0000-000000000ca3');
select is((select previous_rate from public.jobs_near_me() where job_id = (select v::uuid from t where k = 'early')), 450,
  'pay raised: the worker who said No sees the job again, with the old rate');
select is((select job_id::text from public.jobs_near_me() limit 1), (select v from t where k = 'early'),
  'a job whose pay was raised is first in the list');
reset role;

select * from finish();
rollback;

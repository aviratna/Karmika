-- Step 7: work-day actions made without internet, sent later with the
-- phone's time.
begin;
select plan(14);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000007f0', '919800000700'),
  ('00000000-0000-0000-0000-0000000007a1', '919800000701'),
  ('00000000-0000-0000-0000-0000000007a2', '919800000702'),
  ('00000000-0000-0000-0000-0000000007a3', '919800000703'),
  ('00000000-0000-0000-0000-0000000007a4', '919800000704');
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2)
 where id::text like '00000000-0000-0000-0000-0000000007%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-0000000007e0', '00000000-0000-0000-0000-0000000007f0', 'v1',
   extensions.st_geogfromtext('POINT(78.1310 20.3910)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create function pg_temp.code_at(p_job uuid, p_at timestamptz) returns text language sql security definer as $$
  select public.start_code_for(j.start_code_secret, public.start_code_window(p_at), 0,
                               public.setting_int('start_code_length'))
    from public.jobs j where j.id = p_job
$$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

-- A job starting in 30 minutes for 4 workers, all accepted.
select pg_temp.act_as('00000000-0000-0000-0000-0000000007f0');
insert into t values ('job', public.post_job('cotton', 4, now() + interval '30 minutes', 400,
  '00000000-0000-0000-0000-0000000007e0'));
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000007a1');
select public.accept_job((select v::uuid from t where k = 'job'));
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000007a2');
select public.accept_job((select v::uuid from t where k = 'job'));
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000007a3');
select public.accept_job((select v::uuid from t where k = 'job'));
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000007a4');
select public.accept_job((select v::uuid from t where k = 'job'));
reset role;

-- The farmer pressed Start 20 minutes ago with no signal.
select pg_temp.act_as('00000000-0000-0000-0000-0000000007f0');
select throws_ok($$ select public.start_work((select v::uuid from t where k = 'job'), null, null, null,
  now() - interval '30 hours') $$, 'KM010', null, 'an action older than offline_sync_max_hours is refused');
select is(length(public.start_work((select v::uuid from t where k = 'job'), null, null, null,
  now() - interval '20 minutes')), 32, 'a start made offline is accepted later');
reset role;
select ok((select abs(extract(epoch from started_at - (now() - interval '20 minutes'))) < 2
             from public.jobs where id = (select v::uuid from t where k = 'job')),
  'work starts at the time the phone recorded');

-- Worker 1 checked in 15 minutes ago with no signal.
select pg_temp.act_as('00000000-0000-0000-0000-0000000007a1');
select is(public.check_in((select v::uuid from t where k = 'job'),
  pg_temp.code_at((select v::uuid from t where k = 'job'), now() - interval '15 minutes'),
  20.391, 78.131, 10, false, now() - interval '15 minutes') ->> 'result', 'checked_in',
  'an offline check-in is checked with the code of its own time');
reset role;

-- The farmer marked worker 3 present 14 minutes ago, offline.
select pg_temp.act_as('00000000-0000-0000-0000-0000000007f0');
select lives_ok($$ select public.mark_attendance((select v::uuid from t where k = 'job'),
  '00000000-0000-0000-0000-0000000007a3', true, now() - interval '14 minutes') $$,
  'an offline attendance mark is accepted later');
-- ... and pressed Finish 5 minutes ago, offline.
select is(public.finish_work((select v::uuid from t where k = 'job'), now() - interval '5 minutes'), 2,
  'an offline finish makes the receipts');
reset role;
select ok((select minutes between 9 and 10 from public.receipts
            where worker_id = '00000000-0000-0000-0000-0000000007a1'),
  'hours run from the phone''s check-in time to the phone''s finish time');
select ok((select minutes between 8 and 9 from public.receipts
            where worker_id = '00000000-0000-0000-0000-0000000007a3'),
  'a manual mark counts from the time the farmer pressed it');

-- Worker 2's phone had no signal all day; it sends a check-in from 10
-- minutes ago, after the farmer's finish reached the server.
select pg_temp.act_as('00000000-0000-0000-0000-0000000007a2');
select is(public.check_in((select v::uuid from t where k = 'job'),
  pg_temp.code_at((select v::uuid from t where k = 'job'), now() - interval '10 minutes'),
  20.391, 78.131, 10, false, now() - interval '10 minutes') ->> 'result', 'checked_in',
  'a late-arriving check-in from before the finish still counts');
reset role;
select ok((select minutes between 4 and 5 and amount = 400 from public.receipts
            where worker_id = '00000000-0000-0000-0000-0000000007a2'),
  'that worker gets a receipt up to the finish time');
select ok((select check_out_at is not null from public.attendance
            where worker_id = '00000000-0000-0000-0000-0000000007a2'),
  'and is checked out at the finish time');

-- Worker 4's phone says it checked in after the finish: not counted.
select pg_temp.act_as('00000000-0000-0000-0000-0000000007a4');
select is(public.check_in((select v::uuid from t where k = 'job'),
  pg_temp.code_at((select v::uuid from t where k = 'job'), now() - interval '2 minutes'),
  20.391, 78.131, 10, false, now() - interval '2 minutes') ->> 'result', 'job_closed',
  'a check-in from after the finish is refused');
select is(public.check_in((select v::uuid from t where k = 'job'),
  pg_temp.code_at((select v::uuid from t where k = 'job'), now()),
  20.391, 78.131, 10, false) ->> 'result', 'job_closed',
  'an online check-in after the finish is refused');
reset role;
select is((select count(*)::int from public.receipts
            where job_id = (select v::uuid from t where k = 'job')), 3, 'three receipts in all');

select * from finish();
rollback;

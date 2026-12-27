-- Old jobs never started are missed: not current, "expired" in lists.
begin;
select plan(21);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-000000000c81', '919800001801'),  -- farmer
  ('00000000-0000-0000-0000-000000000c82', '919800001802'),  -- worker
  ('00000000-0000-0000-0000-000000000c83', '919800001803');  -- someone else
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'O' || right(id::text, 1)
 where id::text like '00000000-0000-0000-0000-000000000c8%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-00000000c8a0', '00000000-0000-0000-0000-000000000c81', 'v1',
   extensions.st_geogfromtext('POINT(78.140 20.390)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (k text, job uuid);
grant all on t to authenticated;

-- Two jobs the worker accepted: one tomorrow, one in two days.
select pg_temp.act_as('00000000-0000-0000-0000-000000000c81');
insert into t select 'old', public.post_job('cotton', 2, now() + interval '1 day', 400, '00000000-0000-0000-0000-00000000c8a0');
insert into t select 'next', public.post_job('cotton', 2, now() + interval '2 days', 400, '00000000-0000-0000-0000-00000000c8a0');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000c82');
select public.accept_job((select job from t where k = 'old'));
select public.accept_job((select job from t where k = 'next'));
reset role;

-- The first one's start time is now 7 hours ago, and it never started.
update public.jobs set starts_at = now() - interval '7 hours' where id = (select job from t where k = 'old');

select pg_temp.act_as('00000000-0000-0000-0000-000000000c82');
select is((select job_id from public.worker_current_job()), (select job from t where k = 'next'),
          'the worker''s home shows the next job, not the missed one');
select is((select status::text from public.worker_my_jobs() where job_id = (select job from t where k = 'old')), 'expired',
          'My work shows the missed job as over');
select is((select job_id from public.worker_my_jobs() limit 1), (select job from t where k = 'next'),
          'upcoming work comes first in My work');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-000000000c81');
select is((select job_id from public.farmer_current_job()), (select job from t where k = 'next'),
          'the farmer''s home shows the next job');
select is((select status::text from public.farmer_my_jobs() where job_id = (select job from t where k = 'old')), 'expired',
          'Work I gave shows the missed job as over');
select is((select job_id from public.farmer_current_job((select job from t where k = 'old'))),
          (select job from t where k = 'old'), 'the missed job can still be opened by its id');
reset role;

-- 5 hours late is not yet missed (the setting is 6).
update public.jobs set starts_at = now() - interval '5 hours' where id = (select job from t where k = 'old');
select pg_temp.act_as('00000000-0000-0000-0000-000000000c81');
select is((select job_id from public.farmer_current_job()), (select job from t where k = 'old'),
          'a job only a few hours late is still current');
reset role;

-- The scheduled clean-up marks old open jobs expired.
update public.jobs set starts_at = now() - interval '7 hours' where id = (select job from t where k = 'old');
select is(public.expire_old_jobs(), 1, 'the clean-up expires one old open job');
select is((select status::text from public.jobs where id = (select job from t where k = 'old')), 'expired', 'it is now expired');
select is((select status::text from public.jobs where id = (select job from t where k = 'next')), 'open', 'the coming job is untouched');

-- Fix 2: a job the worker cancelled stays in My work for a day.
select pg_temp.act_as('00000000-0000-0000-0000-000000000c82');
select public.cancel_my_place((select job from t where k = 'next'), 'other_work');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000c81');
select is((select reason from public.job_dropouts((select job from t where k = 'next'))), 'other_work',
          'the farmer sees who dropped out, with the reason');
select is((select count(*)::int from public.job_workers((select job from t where k = 'next'))), 0,
          'and they are no longer counted as coming');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000c82');
select throws_ok(format('select * from public.job_dropouts(%L)', (select job from t where k = 'next')), 'KM009', null,
                 'only the farmer sees the drop-outs');
select is((select cancelled_by_me from public.worker_my_jobs() where job_id = (select job from t where k = 'next')), true,
          'a cancelled job shows as cancelled by you');
reset role;
update public.job_responses set responded_at = now() - interval '25 hours'
 where job_id = (select job from t where k = 'next');
select pg_temp.act_as('00000000-0000-0000-0000-000000000c82');
select is((select count(*)::int from public.worker_my_jobs() where job_id = (select job from t where k = 'next')), 0,
          'and is gone after a day');
reset role;

-- Fix 7: the farmer changes the start time; workers are asked again.
select pg_temp.act_as('00000000-0000-0000-0000-000000000c81');
insert into t select 'time', public.post_job('cotton', 2, now() + interval '3 days', 400, '00000000-0000-0000-0000-00000000c8a0');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000c82');
select public.accept_job((select job from t where k = 'time'));
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000c81');
select lives_ok(format('select public.change_job_time(%L, %L)', (select job from t where k = 'time'), now() + interval '3 days 2 hours'),
                'the farmer changes the start time');
select throws_ok(format('select public.change_job_time(%L, %L)', (select job from t where k = 'time'), now() - interval '1 hour'),
                 'KM010', null, 'not to a time already passed');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000c82');
select is((select needs_reconfirm::text || ' ' || reconfirm_reason from public.worker_current_job((select job from t where k = 'time'))),
          'true time', 'the worker is asked "still coming?" because the time changed');
select lives_ok(format('select public.reconfirm_job(%L)', (select job from t where k = 'time')), 'the worker says yes');
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-000000000c83');
select throws_ok(format('select public.change_job_time(%L, %L)', (select job from t where k = 'time'), now() + interval '4 days'),
                 'KM009', null, 'only the farmer can change it');
reset role;

-- Fix 6: a village switched off reads as nothing (the app then asks again).
update public.villages set active = false where id = 'v1';
select pg_temp.act_as('00000000-0000-0000-0000-000000000c82');
select is((select count(*)::int from public.villages where id = 'v1'), 0, 'a switched-off village cannot be read');
reset role;
update public.villages set active = true where id = 'v1';

select * from finish();
rollback;

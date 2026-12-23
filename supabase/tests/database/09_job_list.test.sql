-- "I need work" list: accepted jobs left out, places left, early cancel;
-- start-time choices for the post screen.
begin;
select plan(8);

select is((select value from public.settings where key = 'post_start_times'),
  '["07:00", "08:00", "09:00", "14:00"]'::jsonb, 'start-time choices are a setting (7, 8, 9 AM and 2 PM)');

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000009f0', '919800000900'),
  ('00000000-0000-0000-0000-0000000009a1', '919800000901'),
  ('00000000-0000-0000-0000-0000000009a2', '919800000902');
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2)
 where id::text like '00000000-0000-0000-0000-0000000009%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-0000000009e0', '00000000-0000-0000-0000-0000000009f0', 'v1',
   extensions.st_geogfromtext('POINT(78.1310 20.3910)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

select pg_temp.act_as('00000000-0000-0000-0000-0000000009f0');
insert into t values ('soon', public.post_job('cotton', 3, now() + interval '3 days', 400,
  '00000000-0000-0000-0000-0000000009e0'));
insert into t values ('close', public.post_job('spray', 2, now() + interval '5 hours', 450,
  '00000000-0000-0000-0000-0000000009e0'));
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000009a1');
select is((select count(*)::int from public.jobs_near_me()), 2, 'the worker sees both jobs');
select public.accept_job((select v::uuid from t where k = 'soon'));
select is((select count(*)::int from public.jobs_near_me()), 1, 'a job already accepted is left out of the list');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000009a2');
select is((select workers_needed - workers_taken from public.jobs_near_me()
            where job_id = (select v::uuid from t where k = 'soon')), 2,
  'another worker sees how many places are left');
reset role;

-- Early cancel (3 days ahead: no strike): the job comes back.
select pg_temp.act_as('00000000-0000-0000-0000-0000000009a1');
select public.cancel_my_place((select v::uuid from t where k = 'soon'), 'sick');
select ok(exists (select 1 from public.jobs_near_me() where job_id = (select v::uuid from t where k = 'soon')),
  'after an early cancel the worker sees the job again');
select lives_ok(format('select public.accept_job(%L)', (select v from t where k = 'soon')),
  'and can take it again');

-- Late cancel (5 hours ahead: strike): the job stays hidden.
select public.accept_job((select v::uuid from t where k = 'close'));
select public.cancel_my_place((select v::uuid from t where k = 'close'), 'sick');
select ok(not exists (select 1 from public.jobs_near_me() where job_id = (select v::uuid from t where k = 'close')),
  'after a late cancel (strike) the job stays hidden');

-- "No" keeps it hidden too.
reset role;
select pg_temp.act_as('00000000-0000-0000-0000-0000000009a2');
select public.decline_job((select v::uuid from t where k = 'close'));
select ok(not exists (select 1 from public.jobs_near_me() where job_id = (select v::uuid from t where k = 'close')),
  'a job the worker said No to stays hidden');
reset role;

select * from finish();
rollback;

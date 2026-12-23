-- "My work" lists on the home screen, and opening one job from them.
begin;
select plan(9);

insert into auth.users (id, phone) values
  ('00000000-0000-0000-0000-0000000008f0', '919800000800'),
  ('00000000-0000-0000-0000-0000000008a1', '919800000801'),
  ('00000000-0000-0000-0000-0000000008a2', '919800000802');
update public.villages set location = extensions.st_geogfromtext('POINT(78.130 20.390)') where id = 'v1';
update public.profiles set village_id = 'v1', name = 'P' || right(id::text, 2)
 where id::text like '00000000-0000-0000-0000-0000000008%';
insert into public.places (id, owner_id, village_id, location) values
  ('00000000-0000-0000-0000-0000000008e0', '00000000-0000-0000-0000-0000000008f0', 'v1',
   extensions.st_geogfromtext('POINT(78.1310 20.3910)'));

create function pg_temp.act_as(who text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', who, true);
  set local role authenticated;
end $$;
create temp table t (k text primary key, v text);
grant all on t to authenticated;

-- The farmer asks for work on two days.
select pg_temp.act_as('00000000-0000-0000-0000-0000000008f0');
insert into t values ('tomorrow', public.post_job('cotton', 2, now() + interval '1 day', 400,
  '00000000-0000-0000-0000-0000000008e0'));
insert into t values ('later', public.post_job('spray', 1, now() + interval '3 days', 450,
  '00000000-0000-0000-0000-0000000008e0'));
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000008a1');
select public.accept_job((select v::uuid from t where k = 'tomorrow'));
select public.accept_job((select v::uuid from t where k = 'later'));
select is((select count(*)::int from public.worker_my_jobs()), 2, 'the worker sees both jobs they accepted');
select is((select job_id::text from public.worker_my_jobs() limit 1), (select v from t where k = 'tomorrow'),
  'the soonest work comes first');
select is((select job_id::text from public.worker_current_job((select v::uuid from t where k = 'later'))),
  (select v from t where k = 'later'), 'tapping a job opens that job, not just the next one');
select is((select farmer_name from public.worker_my_jobs() limit 1), 'Pf0', 'the list shows the farmer''s name');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000008a2');
select is((select count(*)::int from public.worker_my_jobs()), 0, 'another worker sees none of it');
select is((select count(*)::int from public.worker_current_job((select v::uuid from t where k = 'later'))), 0,
  'and cannot open someone else''s job');
reset role;

select pg_temp.act_as('00000000-0000-0000-0000-0000000008f0');
select is((select count(*)::int from public.farmer_my_jobs()), 2, 'the farmer sees both jobs they asked for');
select is((select accepted from public.farmer_my_jobs() where job_id = (select v::uuid from t where k = 'tomorrow')), 1,
  'with how many workers are coming');
select is((select job_id::text from public.farmer_current_job((select v::uuid from t where k = 'tomorrow'))),
  (select v from t where k = 'tomorrow'), 'tapping a job opens that job');
reset role;

select * from finish();
rollback;
